part of '../stint_retro_desktop.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [
        if (context.isPhone)
          _IconAct(icon: LucideIcons.plus, label: w.addEntry, act: addTime)
        else
          kit.button(
            context,
            w.addEntry,
            addTime,
            sign: kit.sign(StudioSign.add),
          ),
        ?searchAct,
      ],
      views: _Views(
        label: w.time,
        names: [for (final view in TimeView.values) w.timeView(view)],
        open: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide = _Page.roomOf(context, box) >= 760;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => _Ground(
                    _GroundOf.none,
                    child: WeekReport(c.week, wide: wide),
                  ),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 6, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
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
    final range = w.weekRange(c.week);
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: StintTitle(range, style: context.desk.textTheme.title),
          ),
        ),
        _IconAct(
          icon: LucideIcons.chevronLeftDir,
          label: w.previousWeek,
          act: () => c.shiftWeek(-1),
        ),
        _IconAct(
          icon: LucideIcons.chevronRightDir,
          label: w.nextWeek,
          act: () => c.shiftWeek(1),
        ),
      ],
    );
  }
}

/// The week's hours as one figure against its target, and each day's under it.
class _WeekSheet extends StatefulWidget {
  const _WeekSheet();

  @override
  State<_WeekSheet> createState() => _WeekSheetState();
}

class _WeekSheetState extends State<_WeekSheet> {
  /// The day whose column was pressed, in the week it was.
  (DateTime, int)? pressed;

  @override
  Widget build(BuildContext context) {
    final t = context.desk;
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is lit: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return RetroDesktopSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(w.weekTotal, style: t.textTheme.meta),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              w.duration(total),
              style: t.textTheme.pixel(56, 56, color: t.colors.text),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: w.ofTarget(total, target),
            excludeSemantics: true,
            child: RetroDesktopLinearProgressIndicator(
              label: Text(w.weekTarget),
              quiet: true,
              value: (total / math.max(1, target)).clamp(0, 1),
            ),
          ),
          const SizedBox(height: 8),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: 22),
          _DayBars(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: daily,
            lit: lit,
            height: 132,
            onPressed: (day) => setState(() => pressed = (week, day)),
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
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return _Ground(
      _GroundOf.none,
      child: _Section(
        w.entries,
        child: RetroDesktopWell(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: RetroDesktopAccordion<DateTime>(
            expanded: c.openDays(week, all: !context.isPhone),
            onExpansionChanged: (days) => c.unfoldDays(week, days),
            children: [
              for (final day in c.daysWorked(week))
                RetroDesktopDisclosure(
                  value: day,
                  title: Row(
                    spacing: 11,
                    children: [
                      Expanded(child: Text(w.dayHeading(day), style: text.row)),
                      Text(
                        w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                        style: text.small,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final entry in entries.where((e) => e.date == day))
                        MergeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 11,
                              children: [
                                _FolderMark(entry.project, size: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 1,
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
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
