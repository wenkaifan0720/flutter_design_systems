part of '../stint_nothing.dart';

extension _Time on _WorkspaceState {
  /// The week: what it comes to in dots, and the entries it comes from.
  Widget time() => _Page(
    title: w.time,
    acts: [?searchAct, _begins(w.addEntry, addTime)],
    under: kit.views(
      context,
      StudioViews(
        label: w.time,
        names: [for (final view in TimeView.values) w.timeView(view)],
        open: c.timeView.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      ),
      wide: true,
    ),
    body: WhenReady(
      this,
      timed: true,
      builder: (_) => LayoutBuilder(
        builder: (context, box) {
          final wide =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const _WeekLine(),
              if (c.timeView == TimeView.report)
                WeekReport(c.week, wide: wide)
              else if (wide)
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 24,
                  children: [
                    Expanded(flex: 2, child: _WeekTotal()),
                    Expanded(flex: 3, child: _EntryDays()),
                  ],
                )
              else ...[
                const _WeekTotal(),
                const _EntryDays(),
              ],
            ],
          );
        },
      ),
    ),
  );
}

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                w.weekRange(c.week),
                style: context.look.textTheme.heading,
              ),
            ),
          ),
          _Tool(
            NothingIcons.chevronStart,
            label: w.previousWeek,
            onPressed: () => c.shiftWeek(-1),
            plain: true,
          ),
          _Tool(
            NothingIcons.chevronEnd,
            label: w.nextWeek,
            onPressed: () => c.shiftWeek(1),
            plain: true,
          ),
        ],
      ),
    );
  }
}

/// The week's hours on the way to their target, and each day's in dots.
class _WeekTotal extends StatelessWidget {
  const _WeekTotal();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, type = context.look.textTheme;
    final week = c.week, total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return NothingCard(
      style: NothingStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.all(20)),
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.circular(context.look.corners.dialog),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                _Over(w.weekTotal),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    w.duration(total),
                    maxLines: 1,
                    style: NothingTextTheme.sized(type.display, 40),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _DotLine(target == 0 ? 1 : math.min(1, total / target)),
          const SizedBox(height: 10),
          Facts([w.ofTarget(total, target), w.toTarget(total, target)]),
          const SizedBox(height: 28),
          _DayDots(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayNarrow(addDays(week, i)),
            ],
            said: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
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
    final kit = context.kit, c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    final large = largeText(context), daily = c.dailyMinutes(week);
    final quiet = kit.text(context).small;
    return NothingAccordion<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          NothingDisclosure(
            value: day,
            // Large text gives a day's length a line of its own.
            title: Text(
              large
                  ? '${w.dayHeading(day)}\n${w.duration(daily[day.weekday - 1])}'
                  : w.dayHeading(day),
            ),
            trailing: large
                ? null
                : Text(w.duration(daily[day.weekday - 1]), style: quiet),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in entries.where((e) => e.date == day))
                  NothingListTile(
                    style: const NothingStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsetsDirectional.fromSTEB(0, 7, 28, 7),
                      ),
                    ),
                    leading: kit.projectMark(
                      context,
                      entry.project,
                      small: true,
                    ),
                    title: Text(w.text(entry.note)),
                    subtitle: Facts([
                      w.timeRange(entry),
                      c.projectName(entry.project),
                      if (large) w.duration(entry.end - entry.start),
                    ]),
                    trailing: large
                        ? null
                        : Text(w.duration(entry.end - entry.start)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
