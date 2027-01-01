part of '../stint_terminal.dart';

extension _Time on _WorkspaceState {
  Widget time() => _Page(
    title: w.time,
    acts: [
      if (context.isPhone)
        _SignKey(_signs[StudioSign.add]!, label: w.addEntry, onPressed: addTime)
      else
        _Key(TermButton(label: Text(w.addEntry), onPressed: addTime)),
      ?searchAct,
    ],
    views: TermTabBar(
      showNumbers: false,
      selectedIndex: c.timeView.index,
      onTap: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final view in TimeView.values) Text(w.timeView(view))],
    ),
    body: WhenReady(
      this,
      timed: true,
      builder: (_) => LayoutBuilder(
        builder: (context, box) {
          final grid = context.termGrid;
          final wide = grid.colsIn(box.maxWidth) >= 84;
          const week = _WeekPane(), days = _EntryDays();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: grid.cols(2)),
                child: _weekLine(context),
              ),
              switch (c.timeView) {
                TimeView.report => WeekReport(c.week, wide: wide),
                TimeView.timesheet when wide => const _Beside(
                  [week, days],
                  shares: [5, 7],
                ),
                TimeView.timesheet => const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [week, days],
                ),
              },
            ],
          );
        },
      ),
    ),
  );

  /// The week in view between the ways to the one before and the one after.
  Widget _weekLine(BuildContext context) {
    final glyphs = context.termGlyphs, rtl = w.arabic;
    return Row(
      spacing: context.termGrid.cellWidth,
      children: [
        _SignKey(
          rtl ? glyphs.forward : glyphs.back,
          label: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              w.weekRange(c.week),
              style: context.termTheme.boldStyle,
            ),
          ),
        ),
        _SignKey(
          rtl ? glyphs.back : glyphs.forward,
          label: w.nextWeek,
          onPressed: () => c.shiftWeek(1),
        ),
      ],
    );
  }
}

/// The week's hours against their target, and a bar for each of its days.
class _WeekPane extends StatelessWidget {
  const _WeekPane();

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final c = context.crew.c, w = c.words, week = c.week;
    final daily = c.dailyMinutes(week), most = daily.fold(60, math.max);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final today = week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1;
    double widest(Iterable<String> words) =>
        words.map(grid.widthOf).fold(0, math.max);
    final names = [
      for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
    ];
    final figures = [for (final minutes in daily) w.duration(minutes)];
    final before = widest(names);
    return TermPane(
      title: Text(w.weekTotal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(w.duration(total), style: ink.displayStyle),
          LayoutBuilder(
            builder: (context, box) => TermProgressBar(
              value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
              cols: grid.colsIn(box.maxWidth),
              showPercent: false,
              semanticLabel: w.ofTarget(total, target),
            ),
          ),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const TermDivider(),
          Semantics(
            container: true,
            image: true,
            label:
                '${w.logged}. ${[for (var i = 0; i < 7; i++) '${w.weekday(addDays(week, i))} ${figures[i]}'].join(w.listSeparator)}',
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, box) {
                // Where the hours leave a bar no room they are written "3:30".
                final room = box.maxWidth - before - grid.cols(2 + 4);
                final said = widest(figures) <= room
                    ? figures
                    : [for (final minutes in daily) w.hours(minutes)];
                final after = widest(said);
                return Column(
                  children: [
                    for (final (i, minutes) in daily.indexed)
                      Row(
                        spacing: grid.cellWidth,
                        children: [
                          SizedBox(
                            width: before,
                            child: Text(
                              names[i],
                              softWrap: false,
                              style: i == today ? ink.boldStyle : ink.dimStyle,
                            ),
                          ),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, box) => TermProgressBar(
                                value: minutes / most,
                                cols: grid.colsIn(box.maxWidth),
                                showPercent: false,
                                color: i == today
                                    ? null
                                    : ink.accent.withValues(alpha: .6),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: after,
                            child: Text(
                              said[i],
                              textAlign: TextAlign.end,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: minutes == 0 ? ink.dimStyle : null,
                            ),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The week's entries as a log, each day with its hours, its lines unfolding
/// under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return TermPane(
      title: Text(w.entries),
      trailing: Text(w.number(entries.length)),
      child: TermAccordion<DateTime>(
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            TermDisclosure(
              value: day,
              title: Text(
                '${w.dayHeading(day)}${w.dot}'
                '${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: grid.cols(2),
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.text(entry.note)),
                                Facts([
                                  w.timeRange(entry),
                                  c.projectName(entry.project),
                                ]),
                              ],
                            ),
                          ),
                          Text(
                            w.duration(entry.end - entry.start),
                            style: ink.boldStyle,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
