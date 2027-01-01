part of '../stint_clay.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      topBar: _barOf(
        context,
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
        under: _Switch(
          open: view.index,
          onChanged: (i) => c.showTime(TimeView.values[i]),
          tabs: [for (final view in TimeView.values) Text(w.timeView(view))],
        ),
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekPiece(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ClaySpacing.regular,
              children: [
                const _WeekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: ClaySpacing.large,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 7, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ClaySpacing.large,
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
      spacing: ClaySpacing.small,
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

/// The week's hours against its target, and each day's standing in a row.
class _WeekPiece extends StatelessWidget {
  const _WeekPiece();

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme, text = context.kit.text(context);
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.weekTotal, style: text.quiet),
                Text(
                  w.duration(total),
                  style: theme.textTheme.display.copyWith(
                    color: theme.colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClaySpacing.medium),
          ClayProgressBar(
            value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
            semanticLabel: w.ofTarget(total, target),
          ),
          const SizedBox(height: ClaySpacing.small),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: ClaySpacing.large),
          _Days(
            label: w.logged,
            height: 188,
            figures: true,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: c.dailyMinutes(week),
            today: week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1,
          ),
        ],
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
      builder: (context, box) => ClayAccordion<DateTime>(
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            ClayDisclosure(
              value: day,
              title: Text(w.dayHeading(day)),
              subtitle: Text(w.duration(daily[day.weekday - 1])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.regular,
                children: [
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Row(
                        spacing: ClaySpacing.medium,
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
