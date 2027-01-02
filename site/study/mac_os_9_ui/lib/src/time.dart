part of '../stint_mac_os_9.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      facts: context.inHand ? const [] : [w.weekRange(c.week)],
      acts: [
        if (context.isPhone)
          _IconAct(
            icon: MacOs9Icons.add,
            label: w.addEntry,
            act: addTime,
            bare: true,
          )
        else
          kit.button(
            context,
            w.addEntry,
            addTime,
            sign: kit.sign(StudioSign.add),
          ),
        ?searchAct,
      ],
      views: StudioViews(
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
            final wide = box.maxWidth / StintTextSize.of(context) >= 560;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.px(10),
              children: [
                _weekLine(context),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: context.px(12),
                    children: const [
                      Expanded(flex: 5, child: StintGroup(child: week)),
                      Expanded(flex: 6, child: StintGroup(child: days)),
                    ],
                  ),
                  TimeView.timesheet => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: context.px(12),
                    children: const [week, days],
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
  Widget _weekLine(BuildContext context) => Row(
    spacing: context.px(6),
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: KitText(w.weekRange(c.week), style: kit.text(context).heading),
        ),
      ),
      _IconAct(
        icon: MacOs9Icons.previous,
        label: w.previousWeek,
        act: () => c.shiftWeek(-1),
      ),
      _IconAct(
        icon: MacOs9Icons.next,
        label: w.nextWeek,
        act: () => c.shiftWeek(1),
      ),
    ],
  );
}

/// The week's hours against their target, and each day's under them.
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
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is lit: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return MacOs9GroupBox(
      label: Text(w.weekTotal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KitText(w.duration(total), style: text.heading),
          SizedBox(height: context.px(6)),
          MacOs9ProgressBar(
            value: (total / math.max(1, target)).clamp(0, 1),
            semanticLabel: w.ofTarget(total, target),
          ),
          SizedBox(height: context.px(4)),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          SizedBox(height: context.px(14)),
          _DayBars(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: daily,
            lit: lit,
            height: 110,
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
    return _Section(
      w.entries,
      ground: _GroundOf.none,
      child: MacOs9Accordion<DateTime>(
        multiple: true,
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            MacOs9Disclosure(
              value: day,
              label: Row(
                spacing: context.px(8),
                children: [
                  Expanded(child: KitText(w.dayHeading(day), style: text.row)),
                  KitText(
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
                        padding: EdgeInsets.symmetric(vertical: context.px(3)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: context.px(8),
                          children: [
                            _Folder(entry.project, large: false),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  KitText(w.text(entry.note), style: text.row),
                                  Facts([
                                    c.projectName(entry.project),
                                    w.timeRange(entry),
                                  ]),
                                ],
                              ),
                            ),
                            KitText(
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
    );
  }
}
