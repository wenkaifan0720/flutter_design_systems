part of '../stint_neumorphism.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      bar: _Bar(
        title: w.time,
        acts: [
          ?searchAct,
          // A phone begins one in its bar.
          if (!context.isPhone)
            kit.button(
              context,
              w.addEntry,
              addTime,
              sign: kit.sign(StudioSign.add),
            ),
        ],
        under: _Views(
          StudioViews(
            label: w.time,
            names: [for (final view in TimeView.values) w.timeView(view)],
            open: view.index,
            onChanged: (i) => c.showTime(TimeView.values[i]),
          ),
        ),
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekDial(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                const _WeekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 40,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 7, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 40,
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

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              w.weekRange(c.week),
              style: context.kit.text(context).title,
            ),
          ),
        ),
        _Key(
          LucideIcons.chevronLeftDir,
          label: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        _Key(
          LucideIcons.chevronRightDir,
          label: w.nextWeek,
          onPressed: () => c.shiftWeek(1),
        ),
      ],
    );
  }
}

/// The week's hours on a dial that ends at its target, and each day's under it.
class _WeekDial extends StatelessWidget {
  const _WeekDial();

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 28,
      children: [
        Row(
          spacing: 20,
          children: [
            ExcludeSemantics(
              child: _Dial(
                size: 168,
                value: math.min(total, target) / 60,
                max: math.max(target, 60) / 60,
                figure: w.duration(total),
              ),
            ),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      w.weekTotal,
                      semanticsLabel: '${w.weekTotal} ${w.duration(total)}',
                      style: text.title,
                    ),
                    Text(
                      '${w.weekTarget} ${w.duration(target)}',
                      style: text.quiet,
                    ),
                    Text(w.toTarget(total, target), style: text.quiet),
                  ],
                ),
              ),
            ),
          ],
        ),
        _Days(
          label: w.logged,
          names: [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
          minutes: c.dailyMinutes(week),
          today: week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1,
        ),
      ],
    );
  }
}

/// The hours of a few days, each a groove filled as high as its hours. They are
/// said one after the other.
class _Days extends StatelessWidget {
  const _Days({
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
  Widget build(BuildContext context) {
    final w = context.words;
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: NeumorphicColumnBars(
        labels: names,
        values: [for (final minutes in minutes) minutes / 60],
        now: today < 0 ? null : today,
        nowLabel: w.today,
        format: w.chartHours,
      ),
    );
  }
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words, week = c.week;
    final entries = c.entriesFor(week), daily = c.dailyMinutes(week);
    if (entries.isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    return LayoutBuilder(
      builder: (context, box) => NeumorphicAccordion<DateTime>(
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            NeumorphicDisclosure(
              isFirst: day == c.daysWorked(week).first,
              value: day,
              title: Text(w.dayHeading(day)),
              subtitle: Text(w.duration(daily[day.weekday - 1])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Row(
                        spacing: 12,
                        children: [
                          kit.projectMark(context, entry.project, small: true),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.text(entry.note), style: text.row),
                                Facts([
                                  c.projectName(entry.project),
                                  w.timeRange(entry),
                                ]),
                              ],
                            ),
                          ),
                          Text(
                            w.duration(entry.end - entry.start),
                            style: text.small,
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
