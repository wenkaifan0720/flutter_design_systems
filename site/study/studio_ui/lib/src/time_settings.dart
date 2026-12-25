part of '../stint_studio.dart';

extension _TimeConsole on _WorkspaceState {
  Widget weekSwitch() {
    final full = w.weekRange(c.week),
        compact = w.weekRange(c.week, compact: true);
    return Row(
      spacing: 6,
      children: [
        StudioTransportKey(
          icon: const Icon(LucideIcons.chevronLeftDir),
          tooltip: w.previousWeek,
          size: 48,
          onPressed: () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: full,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, b) {
                  final style = rack.textTheme.title.copyWith(
                    color: rack.colors.onDisplay,
                  );
                  final width = TextPainter.computeWidth(
                    text: TextSpan(text: full, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  return Text(
                    width <= b.maxWidth
                        ? full
                        : compact.replaceFirst(' – ', ' –\n'),
                    textAlign: TextAlign.center,
                    style: style,
                  );
                },
              ),
            ),
          ),
        ),
        StudioTransportKey(
          icon: const Icon(LucideIcons.chevronRightDir),
          tooltip: w.nextWeek,
          size: 48,
          onPressed: () => c.shiftWeek(1),
        ),
      ],
    );
  }

  Widget time() {
    final view = c.timeView;
    return station(
      w.time,
      data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 740;
            final tabs = StudioTabBar(
              selectedIndex: view.index,
              onChanged: (i) => c.showTime(TimeView.values[i]),
              tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            );
            final week = StudioDisplay(child: weekSwitch());
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: StudioSpacing.regular,
              children: [
                if (wide)
                  Row(
                    spacing: 24,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(width: 360, child: week),
                    ],
                  )
                else ...[
                  tabs,
                  week,
                ],
                switch (view) {
                  TimeView.timesheet => _sides(
                    _weekDeck(),
                    _entryDays(wide: wide),
                    wide: wide,
                    flex: (5, 6),
                  ),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - 24) / 2 : null,
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  /// [leading] and [trailing] side by side where the rack is [wide], else one
  /// under the other.
  Widget _sides(
    Widget leading,
    Widget trailing, {
    required bool wide,
    (int, int) flex = (1, 1),
  }) => wide
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [leading, trailing],
        );

  /// The week's deck: its hours on the gauge against their target, its daily
  /// meters, and the lit key that logs more.
  Widget _weekDeck() {
    final week = c.week,
        daily = c.dailyMinutes(c.week),
        days = List.generate(7, (i) => addDays(week, i));
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final colors = rack.colors, type = rack.textTheme;
    final gauge = StudioGauge(
      value: hours,
      max: full,
      // Its ring has no room for a long name.
      label: w.weekTotalShort,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          w.weekTarget,
          style: type.caption.copyWith(color: colors.legendMuted),
        ),
        Text(
          w.duration(target),
          style: type.title.copyWith(color: colors.legend),
        ),
        Text(
          w.toTarget(total, target),
          style: type.caption.copyWith(color: colors.legendMuted),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (scale > 1.4) ...[
          Center(child: gauge),
          goal,
        ] else
          Row(
            spacing: 18,
            children: [
              gauge,
              Expanded(child: goal),
            ],
          ),
        LayoutBuilder(
          builder: (ctx, b) {
            final short =
                b.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) < 290;
            final read = [
              w.logged,
              for (var i = 0; i < 7; i++)
                '${w.weekday(days[i])} ${w.duration(daily[i])}',
            ].join(', ');
            return Semantics(
              label: read,
              child: ExcludeSemantics(
                // The week reads on the rack's own meters in every language:
                // Studio's chart paints no Arabic glyphs yet, so Arabic had
                // the meters and English a gridded web chart (with a 0.0 to
                // 1.0 axis over an empty week): two instruments for one week.
                child: _DailyMeters(
                  words: w,
                  days: days,
                  minutes: daily,
                  short: short,
                ),
              ),
            );
          },
        ),
        StudioButton.lit(
          Text(w.addEntry),
          icon: const Icon(LucideIcons.plus),
          onPressed: addTime,
        ),
      ],
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    // The status view is a pane of glass of its own: one pane, not one set in
    // a display.
    if (entries.isEmpty) {
      return StudioStatusView(
        title: Text(w.noEntries),
        icon: const Icon(LucideIcons.clock3),
      );
    }
    return StudioAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          StudioDisclosure(
            value: day,
            title: Text(
              '${w.dayHeading(day)}${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  StudioListTile(
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    trailingText: large
                        ? null
                        : Text(w.duration(e.end - e.start)),
                    showChevron: false,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final entry = GlobalKey<_TimeEntryState>();
    final saved = await formSheet<bool>(
      title: w.addEntry,
      builder: (_) => _TimeEntry(c, key: entry),
      actions: (close) => [
        (
          label: w.addEntry,
          act: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
        ),
      ],
    );
    if (mounted && saved == true) showStudioToast(context, w.entrySaved);
  }

  Future<void> signOut() async {
    final confirmed = await showStudioDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => StudioDialog(
        title: Text(w.signOutMessage),
        actions: [
          StudioButton.text(
            Text(w.cancel),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          StudioButton(
            Text(w.signOut),
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) c.signIn(false);
  }

  Widget settings() {
    final s = c.settings;
    final prefs = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _ConsoleHeader(w.preferences),
        StudioSelect(
          labelText: w.appearance,
          value: s.appearance,
          items: [
            for (final a in Appearance.values)
              StudioSelectItem(value: a, label: w.appearanceName(a)),
          ],
          onChanged: (v) => s.update(() => s.appearance = v),
        ),
        StudioSelect<double>(
          labelText: w.textSize,
          value: s.scale ?? 0,
          items: [
            StudioSelectItem(value: 0, label: w.system),
            for (final v in [1.0, 1.5, 2.0])
              StudioSelectItem(value: v, label: w.percent(v)),
          ],
          onChanged: (v) => s.update(() => s.scale = v == 0 ? null : v),
        ),
        StudioSelect(
          labelText: w.languageLabel,
          value: s.language,
          items: [
            for (final l in StintLanguage.values)
              StudioSelectItem(value: l, label: l.nativeName),
          ],
          onChanged: (v) => s.update(() => s.language = v),
        ),
        StudioSelect<StudioDensity>(
          labelText: w.density,
          value: rack.density,
          items: [
            StudioSelectItem(value: StudioDensity.standard, label: w.standard),
            StudioSelectItem(
              value: StudioDensity.comfortable,
              label: w.comfortable,
            ),
            StudioSelectItem(value: StudioDensity.compact, label: w.compact),
          ],
          onChanged: widget.chooseDensity,
        ),
      ],
    );
    final account = _ConsoleGroup(
      header: w.account,
      children: [
        StudioListTile(
          title: Text(c.personName('maya')),
          subtitle: Text(w.teamName),
          leading: StudioAvatar(name: c.personName('maya'), size: 36),
        ),
        StudioListTile(
          title: Text(w.signOut),
          leading: const Icon(LucideIcons.logOutDir),
          isDestructiveAction: true,
          showChevron: false,
          onTap: signOut,
        ),
      ],
    );
    final target = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ConsoleHeader(w.weekTarget),
        StudioPanel(
          padding: const EdgeInsets.all(StudioSpacing.regular),
          child: Row(
            spacing: 20,
            children: [
              // From 5 to 60 hours, an hour a stop.
              StudioKnob(
                semanticLabel: w.weekTarget,
                value: (s.weekTarget / 60 - 5) / 55,
                divisions: 55,
                semanticFormatter: (turn) =>
                    w.duration((5 + turn * 55).round() * 60),
                onChanged: (turn) =>
                    s.update(() => s.weekTarget = (5 + turn * 55).round() * 60),
              ),
              // The readout, and under it the knob's travel, as a knob's
              // legend on a rack names its ends.
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      StudioReadout(w.duration(s.weekTarget)),
                      Text(
                        '${w.duration(5 * 60)} – ${w.duration(60 * 60)}',
                        style: rack.textTheme.caption.copyWith(
                          color: rack.colors.legendMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ConsoleHeader(w.about),
        StudioDisplay(
          child: Text(
            w.aboutDetail,
            style: rack.textTheme.body.copyWith(color: rack.colors.onDisplay),
          ),
        ),
      ],
    );
    return station(
      w.settings,
      LayoutBuilder(
        builder: (_, room) => room.maxWidth >= 720
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(flex: 6, child: prefs),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 20,
                      children: [account, target, about],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [account, prefs, target, about],
              ),
      ),
    );
  }
}

/// Seven level meters on the signal glass, with scalable, localized dial markings.
class _TimeEntry extends StatefulWidget {
  const _TimeEntry(this.c, {super.key});
  final StintController c;
  @override
  State<_TimeEntry> createState() => _TimeEntryState();
}

class _TimeEntryState extends State<_TimeEntry> {
  late final d = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );

  /// Saves the entry, or shows what it still needs.
  bool add() => widget.c.addEntry(d);

  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (ctx, _) {
      final c = widget.c,
          w = c.words,
          e = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StudioDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: e['start'],
            onChanged: d.setStart,
          ),
          StudioDisplay(
            padding: EdgeInsets.zero,
            child: StudioFormField(
              errorText: e['end'],
              mergeSemantics: false,
              child: _ClockSetting(
                words: w,
                label: w.ends,
                minute: d.end,
                onChanged: (n) => d.update(() => d.end = n),
              ),
            ),
          ),
          StudioSelect(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                StudioSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (p) => d.update(() => d.project = p),
          ),
          StudioTextField(
            labelText: w.note,
            hintText: w.noteHint,
            minLines: 2,
            maxLines: 4,
            errorText: e['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
        ],
      );
    },
  );
}

class _DailyMeters extends StatelessWidget {
  const _DailyMeters({
    required this.words,
    required this.days,
    required this.minutes,
    required this.short,
  });
  final StintWords words;
  final List<DateTime> days;
  final List<int> minutes;
  final bool short;
  @override
  Widget build(BuildContext context) {
    final t = StudioTheme.of(context);
    final label = t.textTheme.caption.copyWith(color: t.colors.onReadout);
    // A working day's eight hours full scale, as Today's meters read the
    // same week (scaled to its peak, Thursday's 4h was full here and half
    // there, and an empty week ran 0h to 1h).
    final peak = minutes.fold<int>(480, (p, v) => v > p ? v : p);
    final ceiling = ((peak + 479) ~/ 480) * 480;
    Widget each(Widget Function(int i) cell, {CrossAxisAlignment? align}) =>
        Row(
          crossAxisAlignment: align ?? CrossAxisAlignment.center,
          children: [for (var i = 0; i < 7; i++) Expanded(child: cell(i))],
        );
    // The figures and days grow with the reader's text to 1.3 times, as the
    // looks' own chart labels do, and stand in rows of their own, so the
    // meters start on one line however a figure wraps.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: StudioDisplay(
        readout: true,
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (ctx, box) {
            // One form for the week: each day in full where every one fits
            // its column on one line, else all as h:mm; the
            // caption names the hours either way.
            final readings = WeekReadings.fit(
              ctx,
              words: words,
              minutes: minutes,
              style: label,
              slot: box.maxWidth / 7 - 2,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Text(
                  '${words.logged}${words.dot}${words.duration(0)}–${words.duration(ceiling)}',
                  style: label,
                ),
                each(
                  (i) => Text(
                    readings.labels[i],
                    style: label,
                    textAlign: TextAlign.center,
                    softWrap: false,
                    maxLines: 1,
                  ),
                  align: CrossAxisAlignment.end,
                ),
                each(
                  (i) => Center(
                    child: SizedBox(
                      height: 102,
                      child: StudioMeter(
                        axis: Axis.vertical,
                        thickness: 20,
                        level: minutes[i] / ceiling,
                        clip: 1,
                        segments: 20,
                      ),
                    ),
                  ),
                ),
                each(
                  (i) => Text(
                    short
                        ? words.weekdayNarrow(days[i])
                        : words.weekdayShort(days[i]),
                    style: label,
                    textAlign: TextAlign.center,
                  ),
                  align: CrossAxisAlignment.start,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
