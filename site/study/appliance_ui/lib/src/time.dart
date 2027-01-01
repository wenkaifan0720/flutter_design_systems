part of '../stint_appliance.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [
        if (context.isPhone)
          kit.signButton(context, StudioSign.add, w.addEntry, addTime)
        else
          kit.button(
            context,
            w.addEntry,
            addTime,
            sign: kit.sign(StudioSign.add),
          ),
        ?searchAct,
      ],
      views: _ViewTabs(
        key: timeTabs,
        label: w.time,
        open: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
        names: [for (final view in TimeView.values) w.timeView(view)],
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final room =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ApplianceSpacing.regular,
              children: children,
            );
            return view == TimeView.report
                ? column([_weekLine(), WeekReport(c.week, wide: room >= 760)])
                : room >= 780
                ? kit.beside(
                    column([_weekLine(), const _WeekDisplay()]),
                    _WeekSlip(key: ValueKey(c.week)),
                    shares: (6, 5),
                  )
                : column([
                    _weekLine(),
                    const _WeekDisplay(),
                    _WeekSlip(key: ValueKey(c.week)),
                  ]);
          },
        ),
      ),
    );
  }

  /// The week in view, and the keys to the one before and the one after.
  Widget _weekLine() => Row(
    spacing: ApplianceSpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            w.weekRange(c.week),
            style: context.applianceTheme.textTheme.heading.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      for (final (icon, label, by) in [
        (LucideIcons.chevronLeftDir, w.previousWeek, -1),
        (LucideIcons.chevronRightDir, w.nextWeek, 1),
      ])
        ApplianceTooltip(
          message: label,
          child: ApplianceIconButton(
            icon: Icon(icon),
            semanticLabel: label,
            onPressed: () => c.shiftWeek(by),
          ),
        ),
    ],
  );
}

/// The week on the display: a segment for each day, and what it comes to of
/// what Maya means to work.
class _WeekDisplay extends StatelessWidget {
  const _WeekDisplay();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = context.crew.c, w = c.words;
    final week = c.week, total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return AppliancePanel(
      padding: const EdgeInsets.all(_inset),
      child: applianceGlass(
        t,
        padding: const EdgeInsets.all(_inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(w.weekTotal, style: _faint(t)),
                  StintTitle(
                    w.duration(total),
                    style: t.textTheme.display.copyWith(
                      height: 1.2,
                      color: t.colors.onDisplay,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Share(total, target),
                  const SizedBox(height: 8),
                  Text(
                    [
                      '${w.weekTarget} ${w.duration(target)}',
                      w.toTarget(total, target),
                    ].join(w.dot),
                    style: _faint(t),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _DaySegments(
              label: w.hoursByDay,
              names: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
              minutes: c.dailyMinutes(week),
              today: studyToday.difference(week).inDays,
              height: 128,
            ),
          ],
        ),
      ),
    );
  }
}

/// The week as the device prints it: every entry under its day, what each day
/// came to, and the whole at the foot.
class _WeekSlip extends StatelessWidget {
  const _WeekSlip({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    final strong = t.textTheme.label.copyWith(fontWeight: FontWeight.w600);
    return _Slip(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _SlipHead(w.weekRange(week), facts: c.personName('maya')),
          if (entries.isEmpty) ...[
            const _Dashes(),
            Text(
              w.noEntries,
              textAlign: TextAlign.center,
              style: t.textTheme.body,
            ),
          ] else ...[
            RawAccordion<DateTime>(
              expanded: c.openDays(week, all: !context.isPhone),
              onExpansionChanged: (days) => c.unfoldDays(week, days),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final day in c.daysWorked(week)) ...[
                    const _Dashes(),
                    _SlipDay(
                      day,
                      figure: w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                      entries: [...entries.where((e) => e.date == day)],
                    ),
                  ],
                ],
              ),
            ),
            const _Dashes(twice: true),
            _SlipLine(
              Text(w.weekTotal, style: strong),
              w.duration(c.totalMinutes(week)),
              strong: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// A day on the week's slip: what it came to, and its entries, which fold away
/// under it.
class _SlipDay extends StatelessWidget {
  const _SlipDay(this.day, {required this.figure, required this.entries});

  final DateTime day;
  final String figure;
  final List<TimeEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = context.crew.c, w = c.words;
    final name = w.dayHeading(day);
    return RawDisclosure(
      value: day,
      heading: true,
      regionLabel: name,
      motion: t.motion.lid,
      headerBuilder: (context, details) => StintRow(
        reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
        row: RawButton(
          onPressed: details.toggle,
          semanticLabel: [name, figure].join(w.listSeparator),
          excludeSemantics: true,
          builder: (context, states, _) => AnimatedApplianceSurface(
            decoration: _slot(t, states, radius: t.radiusSmallKey),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _Line.reach,
                vertical: 7,
              ),
              child: _SlipLine(
                Row(
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: t.textTheme.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    RotationTransition(
                      turns: Tween(
                        begin: 0.0,
                        end: .5,
                      ).animate(details.animation),
                      child: Icon(
                        LucideIcons.chevronDown,
                        size: 15,
                        color: t.colors.textMuted,
                      ),
                    ),
                  ],
                ),
                figure,
                strong: true,
              ),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, _) => Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final entry in entries)
              _SlipLine(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.text(entry.note), style: t.textTheme.body),
                    Text(
                      [
                        w.timeRange(entry),
                        c.projectName(entry.project),
                      ].join(w.dot),
                      style: t.textTheme.secondary,
                    ),
                  ],
                ),
                w.duration(entry.end - entry.start),
              ),
          ],
        ),
      ),
    );
  }
}
