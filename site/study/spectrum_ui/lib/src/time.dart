part of '../stint_spectrum.dart';

extension _Time on _WorkspaceState {
  /// The week's entries or its report on the sheet, what the week comes to on the
  /// one beside it. That stays from view to view, and the page as wide as it is.
  Widget time() {
    final view = c.timeView, phone = context.isPhone;
    final tabs = SpectrumTabs(
      semanticLabel: w.time,
      selectedIndex: view.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      tabs: [
        for (final view in TimeView.values)
          SpectrumTab(label: w.timeView(view)),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final sheet = view == TimeView.timesheet;
        // The report's table needs more than a page elsewhere does.
        final sided = _Workbench.fits(
          context,
          box.maxWidth,
          page: context.type.scale == SpectrumScale.large ? 730 : 650,
        );
        final page = _Page(
          bar: _barOf(
            context,
            title: w.time,
            acts: [
              kit.signButton(context, StudioSign.add, w.addEntry, addTime),
              ?searchAct,
            ],
          ),
          head: phone
              ? tabs
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _Head(
                      title: w.time,
                      acts: [
                        kit.button(
                          context,
                          w.addEntry,
                          addTime,
                          sign: kit.sign(StudioSign.add),
                        ),
                      ],
                    ),
                    tabs,
                  ],
                ),
          headStays: true,
          body: WhenReady(
            this,
            timed: true,
            builder: (_) => LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  const _WeekLine(),
                  if (!sheet)
                    WeekReport(
                      c.week,
                      wide:
                          box.maxWidth /
                              MediaQuery.textScalerOf(context).scale(1) >=
                          760,
                    )
                  else ...[
                    if (!sided)
                      const SpectrumCard(
                        variant: SpectrumCardVariant.secondary,
                        size: SpectrumSize.l,
                        child: _WeekTotal(),
                      ),
                    const _EntryDays(),
                  ],
                ],
              ),
            ),
          ),
        );
        return _Workbench(
          page: page,
          side: sided && c.state == DataState.ready ? const _WeekTotal() : null,
        );
      },
    );
  }
}

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(w.weekRange(c.week), style: context.type.title.l),
          ),
        ),
        for (final (icon, label, by) in [
          (SpectrumIcons.chevronLeft, w.previousWeek, -1),
          (SpectrumIcons.chevronRight, w.nextWeek, 1),
        ])
          StintEdgeSign(
            sign: 8,
            child: _Tool(icon, label: label, onPressed: () => c.shiftWeek(by)),
          ),
      ],
    );
  }
}

/// The week's hours against its target, and each day's under them.
class _WeekTotal extends StatelessWidget {
  const _WeekTotal();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.weekTotal, style: text.quiet),
              Text(w.duration(total), style: context.type.heading.xl),
            ],
          ),
        ),
        SpectrumMeter(
          labelText: w.weekTarget,
          valueText: w.duration(target),
          value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
          tone: total >= target
              ? SpectrumTone.positive
              : SpectrumTone.informative,
        ),
        Facts([w.toTarget(total, target)]),
        const SpectrumDivider(size: SpectrumDividerSize.s),
        _DayBars(
          label: w.logged,
          names: [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
          minutes: daily,
          today: week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1,
        ),
      ],
    );
  }
}

/// The hours of a few days, today's in the accent.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  @override
  Widget build(BuildContext context) => SpectrumBarChart(
    height: 168,
    semanticLabel: label,
    semanticSummary: [
      for (final (i, name) in names.indexed)
        '$name ${context.words.duration(minutes[i])}',
    ].join(context.words.listSeparator),
    categories: names,
    valueFormat: SpectrumChartValueFormat.custom(
      (hours, _, _) => context.words.duration((hours * 60).round()),
    ),
    highlighted: today < 0 ? null : SpectrumChartPointRef(0, today),
    style: SpectrumStyle.from(
      backgroundColor: context.colors.fill(context.colors.accent),
    ),
    series: [
      SpectrumChartSeries(
        label: label,
        points: [
          for (final (i, minutes) in minutes.indexed)
            SpectrumChartPoint(i.toDouble(), minutes / 60),
        ],
      ),
    ],
  );
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    final daily = c.dailyMinutes(week);
    return SpectrumAccordion<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          SpectrumDisclosure(
            value: day,
            title: Text(
              '${w.dayHeading(day)}${w.dot}'
              '${w.duration(daily[day.weekday - 1])}',
            ),
            child: Column(
              spacing: 16,
              children: [
                for (final entry in entries.where((e) => e.date == day))
                  // Its hours end where the page does, not the day's words.
                  StintRow(
                    reach: const EdgeInsetsDirectional.only(end: 9),
                    row: MergeSemantics(
                      child: Row(
                        spacing: 12,
                        children: [
                          kit.projectMark(context, entry.project, small: true),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 2,
                              children: [
                                Text(w.text(entry.note), style: text.row),
                                Facts([
                                  w.timeRange(entry),
                                  c.projectName(entry.project),
                                ]),
                              ],
                            ),
                          ),
                          Text(
                            w.duration(entry.end - entry.start),
                            style: text.row.copyWith(color: text.faint),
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
  }
}
