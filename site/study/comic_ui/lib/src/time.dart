part of '../stint_comic.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [
        if (context.isPhone)
          _IconAct(icon: LucideIcons.plus, label: w.addEntry, act: addTime)
        else
          ComicButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
        ?searchAct,
      ],
      under: ComicTabBar(
        semanticLabel: w.time,
        selectedIndex: view.index,
        onTap: (i) => c.showTime(TimeView.values[i]),
        tabs: [for (final view in TimeView.values) w.timeView(view)],
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ComicSpace.gap,
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: ComicSpace.gap,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 6, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ComicSpace.gap,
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
      spacing: ComicSpace.close,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(range, style: _lettered(context, range, 24)),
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
    final t = context.comicTheme;
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is lit: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return ComicPanel(
      caption: Text(w.weekTotal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(w.duration(total), style: t.type.number(60)),
          ),
          const SizedBox(height: ComicSpace.close),
          Semantics(
            label: w.ofTarget(total, target),
            excludeSemantics: true,
            child: ComicBar(value: total, of: math.max(1, target), height: 20),
          ),
          const SizedBox(height: ComicSpace.close),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: ComicSpace.room),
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
    // Large text leaves the notes the whole row: how long goes under them.
    final large = largeText(context);
    Widget long(TimeEntry entry) =>
        Text(w.duration(entry.end - entry.start), style: text.small);
    return _Section(
      w.entries,
      child: ComicAccordion<DateTime>(
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            ComicDisclosure(
              value: day,
              title: RawBesideOrUnder(
                spacing: ComicSpace.near,
                end: Text(
                  w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                  style: text.small,
                ),
                child: Text(w.dayHeading(day), style: text.row),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: ComicSpace.close,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: ComicSpace.near,
                          children: [
                            _ProjectMark(entry.project, small: true),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: ComicSpace.fine,
                                children: [
                                  Text(w.text(entry.note), style: text.row),
                                  Facts([
                                    c.projectName(entry.project),
                                    w.timeRange(entry),
                                  ]),
                                  if (large) long(entry),
                                ],
                              ),
                            ),
                            if (!large) long(entry),
                          ],
                        ),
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
