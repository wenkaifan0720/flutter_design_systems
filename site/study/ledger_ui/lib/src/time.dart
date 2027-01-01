part of '../stint_ledger.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final facing = view == TimeView.timesheet && _Facing.roomIn(context);
    return _Page(
      title: w.time,
      folded: facing,
      turns: _Facing.roomIn(context),
      acts: [
        if (context.isPhone)
          _IconAct(icon: LucideIcons.plus, label: w.addEntry, act: addTime)
        else
          LedgerButton(
            Text(w.addEntry),
            icon: const Icon(LucideIcons.plus),
            size: LedgerButtonSize.medium,
            onPressed: addTime,
          ),
        ?searchAct,
      ],
      views: _Tabs(
        key: timeTabs,
        open: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
        names: [for (final view in TimeView.values) w.timeView(view)],
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (context) {
          Widget column(List<Widget> children) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s20,
            children: children,
          );
          const week = _WeekSheet(), days = _EntryDays();
          if (view == TimeView.report) {
            return LayoutBuilder(
              builder: (context, box) => column([
                _weekLine(),
                WeekReport(
                  c.week,
                  wide:
                      box.maxWidth /
                          MediaQuery.textScalerOf(context).scale(1) >=
                      760,
                ),
              ]),
            );
          }
          return facing
              ? _Facing(column([_weekLine(), week]), days)
              : column([_weekLine(), week, days]);
        },
      ),
    );
  }

  /// The week in view, and the ways to the one before and the one after.
  Widget _weekLine() => Row(
    spacing: LedgerSpacing.s4,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(w.weekRange(c.week), style: context.ledgerTheme.barTitle),
        ),
      ),
      _IconAct(
        icon: LucideIcons.chevronLeftDir,
        label: w.previousWeek,
        act: () => c.shiftWeek(-1),
        small: true,
      ),
      _IconAct(
        icon: LucideIcons.chevronRightDir,
        label: w.nextWeek,
        act: () => c.shiftWeek(1),
        small: true,
      ),
    ],
  );
}

/// The week's days, each with its hours as a bar and in their columns, and what
/// they come to beside the target.
class _WeekSheet extends StatelessWidget {
  const _WeekSheet();

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final most = math.max(1, daily.reduce(math.max));
    final names = [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))];
    final width = widestOf(context, names, t.rowTitle, least: 72, gap: 14);
    return _HoursRules(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HoursHead(w.hoursByDay),
          for (final (i, minutes) in daily.indexed) ...[
            if (i > 0) const _Rule(),
            Semantics(
              label: '${names[i]}: ${w.duration(minutes)}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: width,
                      child: Text(
                        names[i],
                        style: t.rowTitle.copyWith(
                          color: minutes == 0 ? t.textTertiary : t.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: minutes / most),
                            duration: LedgerMotion.of(context).slowDuration,
                            curve: Curves.easeOutCubic,
                            builder: (context, share, _) =>
                                FractionallySizedBox(
                                  widthFactor: share,
                                  child: Container(
                                    height: 12,
                                    color: addDays(week, i) == studyToday
                                        ? t.accent
                                        : t.textPrimary,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                    _HoursCell(minutes == 0 ? null : minutes),
                  ],
                ),
              ),
            ),
          ],
          _Sum(
            w.weekTotal,
            total,
            note: [
              '${w.weekTarget} ${w.duration(target)}',
              w.toTarget(total, target),
            ].join(w.dot),
          ),
        ],
      ),
    );
  }
}

/// The week's entries under the day they belong to, each day with what it came
/// to; its lines fold away under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return LedgerAccordion<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          LedgerDisclosure(
            value: day,
            title: Text(w.dayHeading(day)),
            note: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            style: const LedgerStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.only(bottom: 12)),
            ),
            child: _HoursRules(
              child: _Ruled([
                for (final entry in entries.where((e) => e.date == day))
                  _EntryLine(entry, times: true),
              ]),
            ),
          ),
      ],
    );
  }
}
