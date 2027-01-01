part of '../stint_cupertino.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [_SignAct(StudioSign.add, w.addEntry, addTime), ?searchAct],
      under: kit.views(
        context,
        StudioViews(
          label: w.time,
          names: [for (final view in TimeView.values) w.timeView(view)],
          open: view.index,
          onChanged: (i) => c.showTime(TimeView.values[i]),
        ),
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekGroup(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 7, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 28,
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

  /// The week in view, and the ways to the one before and the one after.
  Widget _weekLine() {
    Widget turn(IconData icon, String label, int by) => _Plain(
      least: const Size.square(44),
      onPressed: () => c.shiftWeek(by),
      child: Icon(icon, size: 22, semanticLabel: label),
    );
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              w.weekRange(c.week),
              style: context.type(20, FontWeight.w600),
            ),
          ),
        ),
        turn(CupertinoIcons.back, w.previousWeek, -1),
        turn(CupertinoIcons.forward, w.nextWeek, 1),
      ],
    );
  }
}

/// The week's hours as one figure against its target, and each day's under it, as
/// Screen Time sets them.
class _WeekGroup extends StatefulWidget {
  const _WeekGroup();

  @override
  State<_WeekGroup> createState() => _WeekGroupState();
}

class _WeekGroupState extends State<_WeekGroup> {
  /// The day whose bar was pressed, in the week it was.
  (DateTime, int)? pressed;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is read out: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    final quiet = context.type(15).copyWith(color: context.quiet);
    return _Group(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.weekTotal, style: quiet),
                Text(
                  w.duration(total),
                  style: context.type(34, FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: w.ofTarget(total, target),
            child: _Spent(math.min(total, target), of: target),
          ),
          const SizedBox(height: 8),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: 24),
          Text(
            '${w.weekday(addDays(week, lit))}${w.dot}${w.duration(daily[lit])}',
            style: context.type(17, FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _Days(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            spoken: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
            minutes: daily,
            lit: lit,
            onPressed: (day) => setState(() => pressed = (week, day)),
          ),
        ],
      ),
    );
  }
}

/// The week's entries, a group for each day with its hours. A press on a day's
/// name folds its group, as in a side list of iOS.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return kit.empty(context, title: w.noEntries);
    final minutes = c.dailyMinutes(week);
    return RawAccordion<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final day in c.daysWorked(week))
            RawDisclosure(
              value: day,
              heading: true,
              motion: const RawMotion.timed(
                duration: Duration(milliseconds: 260),
                curve: Curves.easeInOut,
              ),
              headerBuilder: (context, details) => _Press(
                label: [
                  w.dayHeading(day),
                  w.duration(minutes[day.weekday - 1]),
                ].join(w.listSeparator),
                onPressed: details.toggle,
                builder: (context, pressed) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Heading(
                          w.dayHeading(day),
                          small: true,
                          trailing: Text(
                            w.duration(minutes[day.weekday - 1]),
                            style: context
                                .type(15)
                                .copyWith(color: context.quiet),
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: details.isExpanded ? context.down : 0,
                        duration: context.still
                            ? Duration.zero
                            : const Duration(milliseconds: 260),
                        child: Icon(
                          CupertinoIcons.forward,
                          size: 16,
                          color: context.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bodyBuilder: (context, details) => SizeTransition(
                sizeFactor: details.animation,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _Rows([
                    for (final entry in entries.where((e) => e.date == day))
                      MergeSemantics(
                        child: _Row(
                          leading: ExcludeSemantics(
                            child: _ProjectMark(entry.project),
                          ),
                          title: w.text(entry.note),
                          facts: [
                            c.projectName(entry.project),
                            w.timeRange(entry),
                          ].join(w.dot),
                          trailing: Text(
                            w.duration(entry.end - entry.start),
                            style: context
                                .type(17)
                                .copyWith(color: context.quiet),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
