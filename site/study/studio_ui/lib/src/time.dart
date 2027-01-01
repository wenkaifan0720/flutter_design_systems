part of '../stint_studio.dart';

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
        // Over a wide page stands the console with its transport.
        timed: context.isPhone,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final room =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: StudioSpacing.regular,
              children: children,
            );
            return view == TimeView.report
                ? column([_weekLine(), WeekReport(c.week, wide: room >= 760)])
                : room >= 860
                ? kit.beside(
                    column([_weekLine(), const _WeekTape()]),
                    const _EntryDays(),
                    shares: (7, 5),
                  )
                : column([_weekLine(), const _WeekTape(), const _EntryDays()]);
          },
        ),
      ),
    );
  }

  /// The week in view, and the keys to the one before and the one after.
  Widget _weekLine() => Row(
    spacing: StudioSpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            w.weekRange(c.week),
            style: context.studioTheme.textTheme.title.copyWith(
              color: context.studioTheme.colors.legend,
            ),
          ),
        ),
      ),
      for (final (icon, label, by) in [
        (LucideIcons.chevronLeftDir, w.previousWeek, -1),
        (LucideIcons.chevronRightDir, w.nextWeek, 1),
      ])
        StudioIconButton(
          icon: Icon(icon),
          tooltip: label,
          onPressed: () => c.shiftWeek(by),
        ),
    ],
  );
}

/// The week on tape: a track for each project, and on it what was recorded each
/// day, a clip as long as it took.
class _WeekTape extends StatelessWidget {
  const _WeekTape();

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, ink = t.colors, c = context.crew.c;
    final w = c.words, week = c.week, daily = c.dailyMinutes(week);
    final entries = c.entriesFor(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    bool worked(String project) => entries.any((e) => e.project == project);
    int on(String project, int day) => entries
        .where((e) => e.project == project && e.date.weekday - 1 == day)
        .fold(0, (sum, e) => sum + e.end - e.start);
    final projects = [
      for (final project in c.everyProject)
        if (c.data.plans[project.id]?.delivered == false || worked(project.id))
          project.id,
    ];
    // The longest day of a project fills its day.
    final most = [
      1,
      for (final project in projects)
        for (var day = 0; day < 7; day++) on(project, day),
    ].reduce(math.max);
    final caption = t.textTheme.caption.copyWith(color: ink.onReadoutMuted);
    final names = [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))];

    final lines = _DayLines(ink.onReadoutMuted.withValues(alpha: .3));

    Widget lane(String project, int day) => Row(
      spacing: 1,
      children: [
        for (final entry in entries.reversed)
          if (entry.project == project && entry.date.weekday - 1 == day)
            Flexible(
              flex: math.max(1, entry.end - entry.start),
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: _projectLight(context, project),
                  borderRadius: BorderRadius.circular(
                    cornerWith(t.shapeScheme.corners, 4),
                  ),
                ),
              ),
            ),
        if (most - on(project, day) case final rest when rest > 0)
          Spacer(flex: rest),
      ],
    );

    return StudioPanel(
      padding: const EdgeInsets.all(_inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StudioDisplay(
            readout: true,
            padding: EdgeInsets.fromLTRB(
              context.isPhone ? 6 : 12,
              12,
              context.isPhone ? 6 : 12,
              14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                // The heads grow with the text as far as a day is wide; the days
                // under the tape say the same at full size.
                LayoutBuilder(
                  builder: (context, box) => MediaQuery.withClampedTextScaling(
                    maxScaleFactor: math.max(1, box.maxWidth / 7 / 46),
                    child: Builder(
                      builder: (context) {
                        // One way for the whole week: "2h 30m", or "2:30" where a
                        // day is narrower than that.
                        final room = box.maxWidth / 7 - 8;
                        final short = daily.any(
                          (minutes) =>
                              widthOfAll(
                                context,
                                [TextSpan(text: w.duration(minutes))],
                                DefaultTextStyle.of(context).style
                                    .merge(caption),
                              ) >
                              room,
                        );
                        return CustomPaint(
                          painter: lines,
                          child: Row(
                            children: [
                              for (final (i, name) in names.indexed)
                                Expanded(
                                  child: Semantics(
                                    label: '$name: ${w.duration(daily[i])}',
                                    excludeSemantics: true,
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 3,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          StintTitle(
                                            name,
                                            among: names,
                                            style: caption.copyWith(
                                              color:
                                                  addDays(week, i) == studyToday
                                                  ? ink.readoutLit
                                                  : null,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          StintTitle(
                                            daily[i] == 0
                                                ? ' '
                                                : short
                                                ? w.hours(daily[i])
                                                : w.duration(daily[i]),
                                            style: caption.copyWith(
                                              color: ink.onReadout,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      for (final project in projects)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 4,
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 3,
                              ),
                              child: Text(
                                c.projectName(project),
                                style: caption,
                              ),
                            ),
                            CustomPaint(
                              painter: lines,
                              child: Row(
                                children: [
                                  for (var day = 0; day < 7; day++)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                        ),
                                        child: SizedBox(
                                          height: 38,
                                          child: lane(project, day),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          w.weekTotal,
                          style: t.textTheme.label.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        w.duration(total),
                        style: context.kit.text(context).title,
                      ),
                    ],
                  ),
                  ExcludeSemantics(
                    child: StudioMeter(
                      level: (total / math.max(1, target)).clamp(0, 1),
                      clip: 2,
                      segments: 40,
                      thickness: 12,
                    ),
                  ),
                  Facts([
                    '${w.weekTarget} ${w.duration(target)}',
                    w.toTarget(total, target),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The line at the start of each day, and the one after the last.
class _DayLines extends CustomPainter {
  const _DayLines(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var day = 0; day <= 7; day++) {
      canvas.drawRect(
        Rect.fromLTWH(
          (size.width * day / 7).roundToDouble(),
          0,
          1,
          size.height,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DayLines old) => old.color != color;
}

/// The week's entries under the day they belong to, each day with what it came
/// to; its lines fold away under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    final text = kit.text(context);
    if (entries.isEmpty) return kit.empty(context, title: w.noEntries);
    return StintRow(
      reach: _foldReach,
      row: StudioAccordion<DateTime>(
        expanded: c.openDays(week, all: !context.isPhone),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            StudioDisclosure(
              value: day,
              title: _FoldHead(
                w.dayHeading(day),
                w.duration(c.dailyMinutes(week)[day.weekday - 1]),
              ),
              child: _Glass(
                child: _Glass.rows(context, [
                  for (final entry in entries.where((e) => e.date == day))
                    _Track(
                      words: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 1,
                        children: [
                          Text(w.text(entry.note), style: text.row),
                          Text(
                            [
                              w.timeRange(entry),
                              c.projectName(entry.project),
                            ].join(w.dot),
                            style: text.quiet,
                          ),
                        ],
                      ),
                      trailing: Text(
                        w.duration(entry.end - entry.start),
                        style: text.small,
                      ),
                    ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
