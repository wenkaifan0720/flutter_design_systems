part of '../stint_minimal.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      topBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InBar(
            child: MinimalAppBar(
              title: w.time,
              large: false,
              actions: [
                if (context.isPhone)
                  _IconAct(
                    icon: LucideIcons.plus,
                    label: w.addEntry,
                    act: addTime,
                  )
                else
                  MinimalButton(
                    variant: _newAct(context),
                    icon: const Icon(LucideIcons.plus),
                    onPressed: addTime,
                    child: Text(w.addEntry),
                  ),
                ?searchAct,
              ],
            ),
          ),
          _BarTabs(
            selected: view.index,
            onChanged: (i) => c.showTime(TimeView.values[i]),
            names: [for (final view in TimeView.values) w.timeView(view)],
          ),
        ],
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
              spacing: MinimalSpacing.s24,
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 56,
                    children: [
                      Expanded(flex: 5, child: week),
                      Expanded(flex: 7, child: days),
                    ],
                  ),
                  TimeView.timesheet => const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MinimalSpacing.s24,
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
    spacing: MinimalSpacing.s4,
    children: [
      Flexible(
        child: Semantics(
          header: true,
          child: Text(
            w.weekRange(c.week),
            // Joiners keep a Chinese date whole over two lines, and what follows
            // one is cut where the letters are set close.
            style: context.minimalTheme.h2.copyWith(
              letterSpacing: w.language == StintLanguage.zh ? 0 : null,
            ),
          ),
        ),
      ),
      const SizedBox(width: MinimalSpacing.s4),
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

/// The week's hours as one figure against its target, and each day's under it.
class _WeekSheet extends StatefulWidget {
  const _WeekSheet();

  @override
  State<_WeekSheet> createState() => _WeekSheetState();
}

class _WeekSheetState extends State<_WeekSheet> {
  /// The day whose bar was pressed, in the week it was.
  (DateTime, int)? pressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is read out: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return _Group(
      space: MinimalSpacing.s16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.weekTotal, style: text.quiet),
                const SizedBox(height: MinimalSpacing.s4),
                Text(w.duration(total).onOneLine, style: t.display),
              ],
            ),
          ),
          const SizedBox(height: MinimalSpacing.s12),
          MinimalLinearProgressIndicator(
            value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
            semanticLabel: w.ofTarget(total, target),
            tone: MinimalTone.neutral,
            height: 3,
          ),
          const SizedBox(height: MinimalSpacing.s8),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: MinimalSpacing.s32),
          Text(
            '${w.weekday(addDays(week, lit))}${w.dot}${w.duration(daily[lit])}',
            style: text.row,
          ),
          const SizedBox(height: MinimalSpacing.s12),
          MinimalBarChart(
            [for (final minutes in daily) minutes / 60],
            height: 128,
            labels: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            semanticLabel: w.logged,
            format: (hours) => w.duration((hours * 60).round()),
            highlight: lit,
            onBarPressed: (day) => setState(() => pressed = (week, day)),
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
    final t = context.minimalTheme, text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return LayoutBuilder(
      builder: (context, box) => _Group(
        child: MinimalAccordion<DateTime>(
          expanded: c.openDays(week, all: !context.isPhone),
          onExpansionChanged: (days) => c.unfoldDays(week, days),
          children: [
            for (final day in c.daysWorked(week))
              MinimalDisclosure(
                value: day,
                title: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: w.dayHeading(day)),
                      TextSpan(
                        text:
                            '${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                        style: TextStyle(
                          color: t.mutedForeground,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                child: _Ruled([
                  for (final entry in entries.where((e) => e.date == day))
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: MinimalSpacing.s8,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: MinimalSpacing.s16,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: MinimalSpacing.s2,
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
                              w.monoDuration(entry.end - entry.start),
                              style: text.small,
                            ),
                          ],
                        ),
                      ),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}
