part of '../stint_lacquer.dart';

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
              spacing: LacquerSpacing.regular,
              children: children,
            );
            return view == TimeView.report
                ? column([_weekLine(), WeekReport(c.week, wide: room >= 760)])
                : room >= 780
                ? kit.beside(
                    column([_weekLine(), const _WeekSkyline()]),
                    _WeekProgramme(key: ValueKey(c.week)),
                    shares: (6, 5),
                  )
                : column([
                    _weekLine(),
                    const _WeekSkyline(),
                    _WeekProgramme(key: ValueKey(c.week)),
                  ]);
          },
        ),
      ),
    );
  }

  /// The week in view, and the keys to the one before and the one after.
  Widget _weekLine() => Row(
    spacing: LacquerSpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            w.weekRange(c.week),
            style: context.lacquerTheme.textTheme.heading,
          ),
        ),
      ),
      for (final (icon, label, by) in [
        (LucideIcons.chevronLeftDir, w.previousWeek, -1),
        (LucideIcons.chevronRightDir, w.nextWeek, 1),
      ])
        LacquerTooltip(
          message: label,
          child: LacquerButton(
            style: _SendKey.square(context),
            onPressed: () => c.shiftWeek(by),
            semanticLabel: label,
            child: Icon(icon, size: 20),
          ),
        ),
    ],
  );
}

/// The week as a street of towers, one as high as each day's hours, and what it
/// comes to of what Maya means to work.
class _WeekSkyline extends StatelessWidget {
  const _WeekSkyline();

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    final week = c.week, total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return LacquerCard(
      padding: const EdgeInsets.fromLTRB(_inset, 24, _inset, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(w.weekTotal, style: t.textTheme.secondary),
                StintTitle(
                  w.duration(total),
                  style: t.textTheme.figure.copyWith(fontSize: 30),
                ),
                const SizedBox(height: 8),
                _ShareRule(total, target),
                const SizedBox(height: 8),
                Text(
                  [
                    '${w.weekTarget} ${w.duration(target)}',
                    w.toTarget(total, target),
                  ].join(w.dot),
                  style: t.textTheme.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _Skyline(
            label: w.hoursByDay,
            names: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
            minutes: c.dailyMinutes(week),
            today: studyToday.difference(week).inDays,
            height: 168,
          ),
        ],
      ),
    );
  }
}

/// The minutes of a few days as towers on one street, today's in red.
class _Skyline extends StatelessWidget {
  const _Skyline({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 120,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = t.colors, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    final small = _small(t);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      // The words grow with the text as far as a day is wide.
      child: LayoutBuilder(
        builder: (context, box) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: math.max(1, box.maxWidth / 7 / 46),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Semantics(
                    label: '$name: ${w.duration(minutes[i])}',
                    excludeSemantics: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Text(
                              minutes[i] == 0 ? '' : w.hours(minutes[i]),
                              style: small.copyWith(
                                color: c.text,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: height * minutes[i] / most,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _TowerPainter(
                              stone: i == today ? c.lacquer : c.metal,
                              light: i == today
                                  ? c.lineOnLacquer
                                  : c.brightness == Brightness.dark
                                  ? c.surface
                                  : c.background,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 2,
                          width: double.infinity,
                          child: ColoredBox(color: c.metal),
                        ),
                        const SizedBox(height: 6),
                        StintTitle(
                          name,
                          among: names,
                          alignment: Alignment.center,
                          style: small.copyWith(
                            color: i == today ? c.text : null,
                            fontWeight: i == today ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tower that steps back twice on its way up, its windows in long lines.
class _TowerPainter extends CustomPainter {
  const _TowerPainter({required this.stone, required this.light});

  final Color stone, light;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 1) return;
    final middle = size.width / 2, wide = math.min(size.width - 8, 46.0);
    // The steps are as high as they are on a high tower, lower on a low one.
    final step = math.min(16.0, size.height / 5);
    final blocks = [(1.0, 2 * step), (.68, step), (.34, 0.0)];
    final body = Paint()..color = stone;
    for (final (part, top) in blocks) {
      canvas.drawRect(
        Rect.fromLTRB(
          middle - wide * part / 2,
          top,
          middle + wide * part / 2,
          size.height,
        ),
        body,
      );
    }
    final windows = Paint()..color = light.withValues(alpha: .55);
    for (final (x, top) in [
      (0.0, step * .9),
      (-.17, step * 1.7),
      (.17, step * 1.7),
      (-.34, step * 2.7),
      (.34, step * 2.7),
    ]) {
      if (size.height - 6 <= top) continue;
      canvas.drawRect(
        Rect.fromLTRB(
          middle + x * wide - 1,
          top,
          middle + x * wide + 1,
          size.height - 6,
        ),
        windows,
      );
    }
  }

  @override
  bool shouldRepaint(_TowerPainter old) =>
      old.stone != stone || old.light != light;
}

/// The week's entries as a programme: each under its day, what each day came to,
/// and the whole at the foot.
class _WeekProgramme extends StatelessWidget {
  const _WeekProgramme({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    return _Programme(
      title: w.weekRange(week),
      facts: c.personName('maya'),
      children: [
        if (entries.isEmpty)
          Text(
            w.noEntries,
            textAlign: TextAlign.center,
            style: t.textTheme.body,
          )
        else ...[
          RawAccordion<DateTime>(
            expanded: c.openDays(week, all: !context.isPhone),
            onExpansionChanged: (days) => c.unfoldDays(week, days),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, day) in c.daysWorked(week).indexed) ...[
                  if (i > 0) const _Seam(),
                  _Day(
                    day,
                    figure: w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                    entries: [...entries.where((e) => e.date == day)],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          const _Seam(strong: true),
          const SizedBox(height: 10),
          _Leading(w.weekTotal, w.duration(c.totalMinutes(week)), strong: true),
        ],
      ],
    );
  }
}

/// A day of the week's programme: what it came to, and its entries, which fold
/// away under it.
class _Day extends StatelessWidget {
  const _Day(this.day, {required this.figure, required this.entries});

  final DateTime day;
  final String figure;
  final List<TimeEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    final name = w.dayHeading(day);
    return RawDisclosure(
      value: day,
      heading: true,
      regionLabel: name,
      motion: t.motion.panel,
      headerBuilder: (context, details) => StintRow(
        reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
        row: RawButton(
          onPressed: details.toggle,
          semanticLabel: [name, figure].join(w.listSeparator),
          excludeSemantics: true,
          builder: (context, states, _) => _RowFace(
            states,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _Line.reach,
                vertical: 9,
              ),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    child: Row(
                      spacing: 6,
                      children: [
                        Flexible(child: Text(name, style: t.textTheme.heading)),
                        RotationTransition(
                          turns: Tween(
                            begin: 0.0,
                            end: .5,
                          ).animate(details.animation),
                          child: Icon(
                            LucideIcons.chevronDown,
                            size: 15,
                            color: t.colors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(figure, style: _figure(t, strong: true)),
                ],
              ),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final entry in entries)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Leading(
                      w.text(entry.note),
                      w.duration(entry.end - entry.start),
                    ),
                    Text(
                      [
                        w.timeRange(entry),
                        c.projectName(entry.project),
                      ].join(w.dot),
                      style: t.textTheme.secondary,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
