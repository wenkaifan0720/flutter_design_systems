part of '../stint_brutal.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      topBar: _barOf(
        context,
        title: w.time,
        acts: [
          ?searchAct,
          if (context.isPhone)
            _Sign(LucideIcons.plus, label: w.addEntry, onPressed: addTime)
          else
            kit.button(
              context,
              w.addEntry,
              addTime,
              sign: kit.sign(StudioSign.add),
            ),
        ],
        under: _Tabs(
          open: view.index,
          onChanged: (i) => c.showTime(TimeView.values[i]),
          tabs: [
            for (final view in TimeView.values) (w.timeView(view), null, null),
          ],
        ),
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekCell(), days = _EntryDays();
            final gap = kit.cut ? kit.gutter : 0.0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                const _WeekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => const _Beside(
                    week,
                    days,
                    shares: (5, 7),
                  ),
                  TimeView.timesheet => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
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
}

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, c = context.crew.c, w = c.words;
    final range = _Heading(w.weekRange(c.week), small: true);
    final ways = [
      (LucideIcons.chevronLeftDir, w.previousWeek, -1),
      (LucideIcons.chevronRightDir, w.nextWeek, 1),
    ];
    if (kit.cut) {
      return Row(
        spacing: BrutalSpacing.medium,
        children: [
          Expanded(child: range),
          for (final (icon, label, by) in ways)
            _Sign(icon, label: label, onPressed: () => c.shiftWeek(by)),
        ],
      );
    }
    return Column(
      children: [
        IntrinsicHeight(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: kit.margin),
                Expanded(child: Center(child: range)),
                for (final (icon, label, by) in ways) ...[
                  const BrutalRule(vertical: true),
                  _BarCell(
                    label: label,
                    width: 60,
                    onPressed: () => c.shiftWeek(by),
                    child: Icon(icon, size: 22),
                  ),
                ],
              ],
            ),
          ),
        ),
        const BrutalRule(),
      ],
    );
  }
}

/// The week's hours in the largest figures of the page, against their target,
/// and each day's in a bar.
class _WeekCell extends StatelessWidget {
  const _WeekCell();

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme, text = context.kit.text(context);
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return _Cell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(w.weekTotal, style: text.name),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 112),
                  child: FittedBox(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      w.duration(total).onOneLine,
                      style: theme.textTheme.display.copyWith(
                        fontSize: 72,
                        height: 1.1,
                        letterSpacing: -3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: BrutalSpacing.small),
          BrutalProgressBar(
            value: target == 0 ? 0 : (total / target).clamp(0.0, 1.0),
            color: theme.colors.foreground,
            semanticLabel: w.ofTarget(total, target),
          ),
          const SizedBox(height: BrutalSpacing.small),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: BrutalSpacing.extraLarge),
          _Days(
            label: w.logged,
            height: 200,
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

/// The week's entries, each day a line in ink to be opened and shut over its
/// entries.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet;
    final c = context.crew.c, w = c.words, week = c.week;
    final entries = c.entriesFor(week), daily = c.dailyMinutes(week);
    if (entries.isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    final open = c.openDays(week, all: !context.isPhone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.cut ? kit.gutter : 0,
      children: [
        for (final day in c.daysWorked(week))
          _Cell(
            rows: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DayLine(
                  w.dayHeading(day),
                  hours: w.duration(daily[day.weekday - 1]),
                  open: open.contains(day),
                  onPressed: () => c.unfoldDays(week, {
                    for (final one in open)
                      if (one != day) one,
                    if (!open.contains(day)) day,
                  }),
                ),
                if (open.contains(day))
                  for (final entry in entries.where((e) => e.date == day)) ...[
                    const BrutalRule(),
                    _EntryLine(entry),
                  ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DayLine extends StatelessWidget {
  const _DayLine(
    this.name, {
    required this.hours,
    required this.open,
    required this.onPressed,
  });

  final String name, hours;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _PressCell(
    label: '$name${context.words.listSeparator}$hours',
    expanded: open,
    onPressed: onPressed,
    child: Builder(
      builder: (context) {
        final t = context.brutalTheme.textTheme;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sheet.room(context).left,
            vertical: BrutalSpacing.medium,
          ),
          child: Row(
            spacing: BrutalSpacing.medium,
            children: [
              Expanded(child: Text(name, style: t.title)),
              Text(hours, style: t.title),
              Icon(open ? LucideIcons.minus : LucideIcons.plus, size: 20),
            ],
          ),
        );
      },
    ),
  );
}

class _EntryLine extends StatelessWidget {
  const _EntryLine(this.entry);

  final TimeEntry entry;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.sheet.room(context).left,
        vertical: BrutalSpacing.medium,
      ),
      child: MergeSemantics(
        child: Row(
          spacing: BrutalSpacing.medium,
          children: [
            kit.projectMark(context, entry.project, small: true),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: BrutalSpacing.tight,
                children: [
                  Text(w.text(entry.note), style: text.row),
                  Facts([c.projectName(entry.project), w.timeRange(entry)]),
                ],
              ),
            ),
            Text(
              w.duration(entry.end - entry.start),
              style: text.small.copyWith(
                color: context.brutalTheme.colors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
