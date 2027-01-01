part of '../stint_one_design.dart';

extension _Time on _WorkspaceState {
  /// The week: what it comes to, large, and the entries it comes from.
  Widget time() {
    final ready = c.state == DataState.ready;
    final total = ready ? c.totalMinutes(c.week) : 0;
    final target = c.settings.weekTarget;
    final views = Builder(
      builder: (context) => kit.views(
        context,
        StudioViews(
          label: w.time,
          names: [for (final view in TimeView.values) w.timeView(view)],
          open: c.timeView.index,
          onChanged: (i) => c.showTime(TimeView.values[i]),
        ),
        wide: true,
      ),
    );
    final report = c.timeView == TimeView.report;
    final both = wide && !largeText(context) && !report && ready;
    return _Page(
      title: w.time,
      answer: ready ? Text(w.duration(total)) : null,
      under: ready ? Text(w.toTarget(total, target)) : null,
      acts: [?searchAct, _begins(w.addEntry, addTime)],
      views: views,
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => both
            ? kit.beside(
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_WeekLine(), _WeekTotal(named: true)],
                ),
                const _EntryDays(),
                shares: (2, 3),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _WeekLine(),
                  if (report)
                    WeekReport(c.week, wide: wide)
                  else ...[
                    _WeekTotal(named: !_Page.isTall(context)),
                    const SizedBox(height: 20),
                    const _EntryDays(),
                  ],
                ],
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
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 18, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                w.weekRange(c.week),
                style: context.look.textTheme.title,
              ),
            ),
          ),
          _Tool(
            OneIcons.chevronStart,
            label: w.previousWeek,
            onPressed: () => c.shiftWeek(-1),
          ),
          _Tool(
            OneIcons.chevronEnd,
            label: w.nextWeek,
            onPressed: () => c.shiftWeek(1),
          ),
        ],
      ),
    );
  }
}

/// Each day's hours as a bar. [named], it says what they come to, where the page
/// doesn't.
class _WeekTotal extends StatelessWidget {
  const _WeekTotal({required this.named});

  final bool named;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, type = context.look.textTheme;
    final week = c.week, total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return OneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (named) ...[
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.weekTotal, style: context.kit.text(context).heading),
                  const SizedBox(height: 2),
                  Text(w.duration(total), style: type.largeTitle),
                ],
              ),
            ),
            Facts([w.ofTarget(total, target), w.toTarget(total, target)]),
            const SizedBox(height: 22),
          ],
          _Days(
            label: w.logged,
            height: 120,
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
    return OneAccordion<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          OneDisclosure(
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
                  OneListTile(
                    style: const OneStyle(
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
