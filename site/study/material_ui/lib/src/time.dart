part of '../stint_material.dart';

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
            const week = _WeekCard(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 32,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 7, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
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
  Widget _weekLine() => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(w.weekRange(c.week), style: context.type.titleLarge),
        ),
      ),
      IconButton(
        tooltip: w.previousWeek,
        onPressed: () => c.shiftWeek(-1),
        icon: const Icon(Icons.chevron_left),
      ),
      IconButton(
        tooltip: w.nextWeek,
        onPressed: () => c.shiftWeek(1),
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}

/// The week's hours as one figure against its target, and each day's under it.
class _WeekCard extends StatefulWidget {
  const _WeekCard();

  @override
  State<_WeekCard> createState() => _WeekCardState();
}

class _WeekCardState extends State<_WeekCard> {
  /// The day whose bar was pressed, in the week it was.
  (DateTime, int)? pressed;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), type = context.type;
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is read out: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.weekTotal, style: text.quiet),
                  Text(w.duration(total), style: type.displaySmall),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
              semanticsLabel: w.ofTarget(total, target),
            ),
            const SizedBox(height: 8),
            Facts([
              '${w.weekTarget} ${w.duration(target)}',
              w.toTarget(total, target),
            ]),
            const SizedBox(height: 24),
            Text(
              '${w.weekday(addDays(week, lit))}${w.dot}${w.duration(daily[lit])}',
              style: type.titleMedium,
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
      ),
    );
  }
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    final open = c.openDays(week, all: !context.isPhone);
    final minutes = c.dailyMinutes(week);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in c.daysWorked(week))
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              key: ValueKey(day),
              shape: const Border(),
              tilePadding: EdgeInsets.zero,
              initiallyExpanded: open.contains(day),
              onExpansionChanged: (opens) => c.unfoldDays(week, {
                for (final other in c.openDays(week, all: !context.isPhone))
                  if (other != day) other,
                if (opens) day,
              }),
              title: Text.rich(
                TextSpan(
                  text: w.dayHeading(day),
                  style: context.type.titleSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                  children: [
                    TextSpan(
                      text: '${w.dot}${w.duration(minutes[day.weekday - 1])}',
                      style: text.quiet,
                    ),
                  ],
                ),
              ),
              children: [
                for (final entry in entries.where((e) => e.date == day))
                  MergeSemantics(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: _ProjectMark(entry.project),
                      title: Text(w.text(entry.note)),
                      subtitle: Text(
                        [
                          c.projectName(entry.project),
                          w.timeRange(entry),
                        ].join(w.dot),
                      ),
                      trailing: Text(
                        w.duration(entry.end - entry.start),
                        style: context.type.labelLarge,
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
