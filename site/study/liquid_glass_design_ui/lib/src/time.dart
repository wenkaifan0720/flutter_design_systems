part of '../stint_liquid_glass_design.dart';

extension _Time on _Desk {
  void addTime() {
    if (c.place != Place.time) c.navigate(Place.time);
    redraw(() {
      entry?.dispose();
      entry = EntryDraft(studyToday);
    });
  }

  void _closeEntry() => redraw(() => entry = null);

  ExpansibleController _fold(DateTime day, bool open) {
    final fold = dayFolds.putIfAbsent(day, ExpansibleController.new);
    if (fold.isExpanded != open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || fold.isExpanded == open) return;
        open ? fold.expand() : fold.collapse();
      });
    }
    return fold;
  }

  Widget time() {
    final scroll = scrolls[Place.time]!;
    final report = c.timeView == TimeView.report;
    return page(
      scroll: scroll,
      title: w.place(Place.time),
      trailing: [barButton(w.addEntry, CupertinoIcons.plus, addTime)],
      body: (room) => data(
        () => _Scroll(
          controller: scroll,
          padding: room,
          children: [
            Padding(
              padding: _sides(context).copyWith(bottom: 16),
              child: Center(
                child: GlassSegmentedControl<TimeView>(value: c.timeView, onChanged: c.showTime, tabs: true, children: {for (final v in TimeView.values) v: Text(w.timeView(v))}),
              ),
            ),
            _weekSwitch(),
            const SizedBox(height: 16),
            if (report) ..._report() else ..._timesheet(),
          ],
        ),
      ),
    );
  }

  // The week shown, with keys to the one before and after.
  Widget _weekSwitch() => Padding(
    padding: _sides(context),
    child: Row(
      spacing: 12,
      children: [
        GlassButton.round(diameter: 40, semanticLabel: w.previousWeek, onPressed: () => c.shiftWeek(-1), icon: const Icon(CupertinoIcons.left_chevron, size: 18)),
        Expanded(
          child: Text(
            // Between the keys, large text has room for the month once.
            w.weekRange(c.week, compact: MediaQuery.textScalerOf(context).scale(10) > 15),
            semanticsLabel: w.weekRange(c.week),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        GlassButton.round(diameter: 40, semanticLabel: w.nextWeek, onPressed: () => c.shiftWeek(1), icon: const Icon(CupertinoIcons.right_chevron, size: 18)),
      ],
    ),
  );

  /// The days under the week's bars: their names, or with large text on a phone, where those would be cut, the letters that tell them apart.
  List<String> _weekNames(DateTime week) => MediaQuery.sizeOf(context).shortestSide < 600 && MediaQuery.textScalerOf(context).scale(10) > 15
      ? w.weekdayLetters
      : [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))];

  List<Widget> _timesheet() {
    final week = c.week, s = c.settings;
    final total = c.totalMinutes(week), progress = c.weekProgress;
    final daily = c.dailyMinutes(week);
    final days = c.daysWorked(week);
    // A phone unfolds the latest day; a window with room, every day.
    final all = MediaQuery.sizeOf(context).width >= 600;
    final open = c.openDays(week, all: all);
    final muted = _Ink.secondary.at(context);
    return [
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            GlassGauge(
              value: progress.hours,
              max: progress.scale,
              label: Text(w.weekTarget),
              valueLabel: Text(w.ofTarget(total, s.weekTarget), textAlign: TextAlign.center),
              semanticLabel: w.weekTarget,
            ),
            // Centred, as the gauge's name and value are (SwiftUI's Gauge in a Form).
            Text(
              w.toTarget(total, s.weekTarget),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: muted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _Card(
        child: SizedBox(
          height: _chartHigh(context, 180),
          child: GlassBarChart(
            semanticLabel: w.hoursWorked,
            categories: _weekNames(week),
            series: [
              GlassChartSeries(label: w.hoursWorked, values: [for (final m in daily) m / 60]),
            ],
            valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration((v * 60).round())),
          ),
        ),
      ),
      _cardRoom,
      if (days.isEmpty)
        GlassListSection(children: [GlassListRow(title: Text(w.noEntries))])
      else
        GlassListSection(
          header: Text(w.entries),
          children: [
            for (final day in days)
              GlassDisclosure(
                key: ValueKey('day-${day.toIso8601String()}'),
                controller: _fold(day, open.contains(day)),
                initiallyExpanded: open.contains(day),
                onExpansionChanged: (on) => c.unfoldDays(week, on ? {...c.openDays(week, all: all), day} : ({...c.openDays(week, all: all)}..remove(day))),
                title: Text('${w.dayHeading(day)}${w.dot}${w.duration(daily[day.weekday - 1])}'),
                children: [
                  for (final e in c.entriesFor(week).where((e) => e.date == day))
                    GlassListRow(
                      title: Text(w.text(e.note)),
                      subtitle: Text('${w.timeRange(e)}${w.dot}${c.projectName(e.project)}'),
                      additionalInfo: Text(w.duration(e.end - e.start)),
                    ),
                ],
              ),
          ],
        ),
    ];
  }

  List<Widget> _report() {
    final review = c.weekReview;
    final grid = c.hoursGrid;
    final measured = c.measuredTasks;
    final series = c.estimateSeries;
    return [
      Padding(
        padding: _sides(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            GlassStat(
              label: w.weekTotal,
              value: w.duration(review.total),
              change: review.change == 0 ? null : w.duration(review.change.abs()),
              trend: review.change == 0 ? null : (review.change > 0 ? RawStatTrend.up : RawStatTrend.down),
              comparison: w.weekBefore,
              shadow: false,
            ),
            GlassStat(label: w.averageDay, value: w.duration(review.average), comparison: w.overDays(review.days), shadow: false),
          ],
        ),
      ),
      _cardRoom,
      _Section(
        header: w.hoursWorked,
        // Each day a band 32 points high, which grows with its name.
        child: SizedBox(
          height: grid.days.length * (MediaQuery.textScalerOf(context).scale(18) + 14) + MediaQuery.textScalerOf(context).scale(64),
          child: GlassHeatmap(
            semanticLabel: c.hoursSpoken,
            values: grid.minutes,
            rowLabels: grid.days,
            columnLabels: grid.hours,
            valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration(v.round())),
          ),
        ),
      ),
      _Section(
        header: w.estimateAndActual,
        child: measured.isEmpty
            ? Text(w.noMeasuredTasks)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text(c.estimateSpoken, style: const TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(
                    height: _chartHigh(context, 220),
                    child: GlassScatterChart(
                      semanticLabel: w.estimateAndActualHelp,
                      series: [
                        for (final s in series) GlassChartSeries(label: s.label, x: [for (final p in s.points) p.x], values: [for (final p in s.points) p.y]),
                      ],
                      valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration(v.round())),
                      formatX: (v) => w.duration(v.round()),
                    ),
                  ),
                ],
              ),
      ),
    ];
  }

  /// A new entry on a sheet: when it began (its day and time on one capsule), when it ended, the project and a note.
  Widget entrySheet(Widget child) {
    final d = entry;
    return GlassSheet(
      open: d != null,
      onOpenChanged: (open) {
        if (!open) _closeEntry();
      },
      heights: sheetHeights(const [.75, 1]),
      card: _mac(context) ? _macCard(400, 288) : const Size(580, 660),
      grouped: true,
      semanticLabel: w.addEntry,
      content: (context) {
        final draft = d ?? EntryDraft(studyToday);
        return ListenableBuilder(
          listenable: draft,
          builder: (context, _) {
            final errors = draft.submitted ? draft.errors(w) : const <String, String>{};
            final red = _Ink.red.at(context);
            Widget? said(String key) => switch (errors[key]) {
              final error? => Semantics(
                liveRegion: true,
                child: Text(error, style: TextStyle(color: red)),
              ),
              null => null,
            };
            void add() {
              if (c.addEntry(draft)) {
                _closeEntry();
                GlassToaster.show(context, RawToast(message: w.entrySaved));
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sheetBar(
                  w.addEntry,
                  leading: barButton(w.cancel, CupertinoIcons.xmark, _closeEntry),
                  trailing: GlassButtonGroup(
                    tint: _Ink.accent(context),
                    items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.addEntry, onPressed: add)],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(top: 6, bottom: _mac(context) ? 12 : 30),
                    children: [
                      GlassListSection(
                        footer: said('start') ?? said('end'),
                        children: [
                          _Field(
                            w.starts,
                            GlassDatePicker(
                              value: draft.startsAt ?? atMinute(draft.date, draft.start),
                              firstDate: DateTime(2026),
                              lastDate: DateTime(2028),
                              currentDate: studyToday,
                              mode: GlassDateWheelMode.dateAndTime,
                              use24HourFormat: true,
                              semanticLabel: w.starts,
                              onChanged: draft.setStart,
                            ),
                          ),
                          _Field(
                            w.ends,
                            GlassDatePicker(
                              value: atMinute(draft.date, draft.end),
                              firstDate: DateTime(2026),
                              lastDate: DateTime(2028),
                              mode: GlassDateWheelMode.time,
                              use24HourFormat: true,
                              semanticLabel: w.ends,
                              onChanged: (v) => draft.update(() => draft.end = minuteOfDay(v)),
                            ),
                          ),
                        ],
                      ),
                      GlassListSection(
                        footer: said('project'),
                        children: [
                          _Field(
                            w.project,
                            GlassMenuPicker<String>(
                              value: draft.project,
                              options: [for (final p in projects) p.id],
                              labelOf: c.projectName,
                              semanticLabel: w.project,
                              onChanged: (v) => draft.update(() => draft.project = v),
                            ),
                          ),
                        ],
                      ),
                      GlassListSection(
                        footer: said('note'),
                        children: [
                          GlassTextField(hintText: w.noteHint, semanticLabel: w.note, fieldStyle: GlassTextFieldStyle.plain, onChanged: (v) => draft.update(() => draft.note = v)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
      child: child,
    );
  }
}
