part of '../stint_we_design.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final phone = context.isPhone;
    final tabs = kit._tabs(
      context,
      StudioViews(
        label: w.time,
        names: [for (final view in TimeView.values) w.timeView(view)],
        open: c.timeView.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      ),
    );
    return _Page(
      bar: _barOf(context, title: w.time),
      under: tabs,
      head: Column(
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
                act: StudioAct.main,
                sign: kit.sign(StudioSign.add),
              ),
            ],
          ),
          Align(alignment: AlignmentDirectional.centerStart, child: tabs),
        ],
      ),
      footer: phone
          ? kit.button(
              context,
              w.addEntry,
              addTime,
              act: StudioAct.main,
              wide: true,
            )
          : null,
      body: WhenReady(
        this,
        timed: true,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                const _WeekSwitch(),
                switch (c.timeView) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => kit.beside(
                    week,
                    days,
                    shares: (5, 7),
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [week, days],
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The week in view, and the ways to the ones round it.
class _WeekSwitch extends StatelessWidget {
  const _WeekSwitch();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week, kit = context.kit;
    final away = mondayOf(studyToday).difference(week).inDays ~/ 7;
    final name = Text(
      w.weekRange(week),
      textAlign: TextAlign.center,
      style: kit.text(context).name,
    );
    Widget turn(WeIconData icon, String label, int by) =>
        _Tool(icon, label: label, onPressed: () => c.shiftWeek(by));
    return Row(
      mainAxisAlignment: context.isPhone
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      spacing: 8,
      children: [
        StintEdgeSign(
          sign: 10,
          atStart: true,
          child: turn(WeIcons.chevronStart, w.previousWeek, -1),
        ),
        Flexible(
          child: away == 0
              ? name
              // Back to this week.
              : kit.press(
                  context,
                  label: w.weekRange(week),
                  onPressed: () => c.shiftWeek(away),
                  child: name,
                ),
        ),
        StintEdgeSign(
          sign: context.isPhone ? 10 : 24,
          child: turn(WeIcons.chevronEnd, w.nextWeek, 1),
        ),
      ],
    );
  }
}

/// How much of the week is logged, and on which days.
class _WeekSheet extends StatelessWidget {
  const _WeekSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return _Block(
      title: w.weekTotal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(w.duration(total), style: context.type.figure),
          WeProgressBar(
            value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
            semanticLabel: w.ofTarget(total, target),
          ),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          _Bars(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: c.dailyMinutes(week),
          ),
        ],
      ),
    );
  }
}

/// Hours day by day.
class _Bars extends StatelessWidget {
  const _Bars({
    required this.label,
    required this.names,
    required this.minutes,
    this.height = 200,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final double height;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return WeBarChart(
      semanticLabel: label,
      semanticSummary: [
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      height: height,
      categories: names,
      valueFormat: WeChartValueFormat.custom(
        (hours, _, _) => w.duration((hours * 60).round()),
      ),
      series: [
        WeChartSeries(
          label: label,
          points: [
            for (final (i, minutes) in minutes.indexed)
              WeChartPoint(i.toDouble(), minutes / 60),
          ],
        ),
      ],
    );
  }
}

/// What was done, day by day; a day folds up to its hours.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final text = kit.text(context), week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return kit.empty(context, title: w.noEntries);
    return _Block(
      title: w.logged,
      padding: EdgeInsets.zero,
      child: WeAccordion<DateTime>(
        framed: false,
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            WeDisclosure(
              value: day,
              title: Text(w.dayHeading(day), style: text.name),
              trailing: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Row(
                        spacing: 12,
                        children: [
                          kit.projectMark(context, entry.project),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                            style: text.row.copyWith(
                              color: context.colors.inkMuted,
                            ),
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
