part of '../stint_northern_lights.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      bar: _Bar(
        title: w.time,
        acts: [
          ?searchAct,
          // A phone begins one beside its bar.
          if (!context.isPhone)
            kit.button(
              context,
              w.addEntry,
              addTime,
              sign: kit.sign(StudioSign.add),
            ),
        ],
        under: kit.views(
          context,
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
            const week = _WeekHours(), days = _EntryDays();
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
          AuroraIcons.chevronStart,
          label: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        _AtEnd(
          child: _Key(
            AuroraIcons.chevronEnd,
            label: w.nextWeek,
            onPressed: () => c.shiftWeek(1),
          ),
        ),
      ],
    );
  }
}

/// The week's hours on a line that ends at its target, and a bar for each day.
class _WeekHours extends StatelessWidget {
  const _WeekHours();

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), theme = context.aurora;
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(w.weekTotal, style: text.quiet),
              Text(
                w.duration(total),
                style: theme.textTheme.display.copyWith(
                  fontSize: 44,
                  height: 1.15,
                  color: theme.colors.ink,
                  fontVariations: const [FontVariation.weight(300)],
                  fontFeatures: const [FontFeature.proportionalFigures()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _Track(
                  spent: total.toDouble(),
                  estimate: math.max(total, target).toDouble(),
                ),
              ),
              Text(
                [
                  '${w.weekTarget} ${w.duration(target)}',
                  w.toTarget(total, target),
                ].join(w.dot),
                style: text.quiet,
              ),
            ],
          ),
        ),
        _Days(
          label: w.logged,
          names: [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
          minutes: c.dailyMinutes(week),
          today: week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1,
          height: 220,
          figures: true,
        ),
      ],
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
    return StintRow(
      // Its names begin and end where the page's do.
      reach: const EdgeInsets.symmetric(horizontal: 10),
      row: AuroraAccordion<DateTime>(
        framed: false,
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            AuroraDisclosure(
              value: day,
              title: Text(w.dayHeading(day)),
              trailing: Text(
                w.duration(daily[day.weekday - 1]),
                style: text.quiet,
              ),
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
