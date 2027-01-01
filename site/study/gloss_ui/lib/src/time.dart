part of '../stint_gloss.dart';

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
              spacing: GlossSpacing.regular,
              children: children,
            );
            return view == TimeView.report
                ? column([_weekLine(), WeekReport(c.week, wide: room >= 760)])
                : room >= 780
                ? kit.beside(
                    column([_weekLine(), const _WeekTubes()]),
                    _WeekEntries(key: ValueKey(c.week)),
                    shares: (6, 5),
                  )
                : column([
                    _weekLine(),
                    const _WeekTubes(),
                    _WeekEntries(key: ValueKey(c.week)),
                  ]);
          },
        ),
      ),
    );
  }

  /// The week in view, and the keys to the one before and the one after.
  Widget _weekLine() => Row(
    spacing: GlossSpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            w.weekRange(c.week),
            style: context.glossTheme.textTheme.title,
          ),
        ),
      ),
      for (final (icon, label, by) in [
        (LucideIcons.chevronLeftDir, w.previousWeek, -1),
        (LucideIcons.chevronRightDir, w.nextWeek, 1),
      ])
        GlossIconButton(
          icon: Icon(icon),
          tooltip: label,
          onPressed: () => c.shiftWeek(by),
        ),
    ],
  );
}

/// The week in glass: a tube for each day, filled as high as its hours, and what it
/// comes to of what Maya means to work.
class _WeekTubes extends StatelessWidget {
  const _WeekTubes();

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = context.crew.c, w = c.words;
    final week = c.week, total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return GlossCard(
      padding: const EdgeInsets.all(_Well.inset),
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
                  style: t.textTheme.display.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 8),
                _Tube(total, target),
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
          const SizedBox(height: 20),
          _DayTubes(
            label: w.hoursByDay,
            names: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
            minutes: c.dailyMinutes(week),
            today: studyToday.difference(week).inDays,
            height: 150,
          ),
        ],
      ),
    );
  }
}

/// The minutes of a few days in upright tubes, today's day in bold.
class _DayTubes extends StatelessWidget {
  const _DayTubes({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 96,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  static const _width = 30.0;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors, w = context.words;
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
                      spacing: 6,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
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
                        SizedBox(
                          width: _width,
                          height: height,
                          child: GlossSurface(
                            decoration: GlossSurfaceDecoration.well(
                              c,
                              radius: t.corner(_width / 2),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: minutes[i] == 0
                                  ? null
                                  : SizedBox(
                                      width: _width,
                                      height: math.max(
                                        _width,
                                        height * minutes[i] / most,
                                      ),
                                      child: GlossSurface(
                                        decoration: GlossSurfaceDecoration.gel(
                                          c,
                                          radius: t.corner(_width / 2),
                                        ).copyWith(lift: .2),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        StintTitle(
                          name,
                          among: names,
                          alignment: Alignment.center,
                          style: i == today
                              ? _set(
                                  small.copyWith(color: c.jadeText),
                                  FontWeight.w700,
                                )
                              : small,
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

/// The week's entries under the day they belong to, each day with what it came to;
/// its lines fold away under its triangle.
class _WeekEntries extends StatelessWidget {
  const _WeekEntries({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return _Well(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          const _Seam(),
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 11),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    w.weekTotal,
                    style: _set(_name(t), FontWeight.w600),
                  ),
                ),
                Text(
                  w.duration(c.totalMinutes(week)),
                  style: _figure(t, strong: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.figure, required this.entries});

  final DateTime day;
  final String figure;
  final List<TimeEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = context.crew.c, w = c.words;
    return _Fold(
      value: day,
      name: w.dayHeading(day),
      figure: figure,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final entry in entries)
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: GlossSpacing.medium,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.text(entry.note), style: _name(t)),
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
                  Text(w.duration(entry.end - entry.start), style: _figure(t)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
