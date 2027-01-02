part of '../stint_carbon.dart';

extension _Time on _WorkspaceState {
  /// The week: what it comes to, and its days, each with when the work was done.
  Widget time() => Builder(
    builder: (context) {
      final report = c.timeView == TimeView.report;
      return _Page(
        title: w.time,
        acts: [?searchAct, _begins(w.addEntry, addTime)],
        views: kit.views(
          context,
          StudioViews(
            label: w.time,
            names: [for (final view in TimeView.values) w.timeView(view)],
            open: c.timeView.index,
            onChanged: (i) => c.showTime(TimeView.values[i]),
          ),
          wide: true,
        ),
        body: WhenReady(
          this,
          timed: true,
          builder: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _WeekLine(),
              if (report)
                WeekReport(c.week, wide: wide)
              else ...[
                const _WeekTotal(),
                const SizedBox(height: 12),
                const _EntryDays(),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// When in the day the work of a [week] was done.
class _HoursOf {
  _HoursOf(this.c, this.week);

  final StintController c;
  final DateTime week;

  late final _entries = c.entriesFor(week);
  late final _worked = c.workedHours(week);

  /// The hours the bars run over, in minutes.
  late final int from = _worked.firstHour * 60,
      to = from + _worked.minutes.first.length * 60;

  /// The entries of [day], from the first.
  List<TimeEntry> on(DateTime day) => [
    for (final entry in _entries)
      if (entry.date == day) entry,
  ]..sort((a, b) => a.start.compareTo(b.start));

  int minutesOn(DateTime day) =>
      on(day).fold(0, (sum, entry) => sum + entry.end - entry.start);
}

/// When the work of a day was done, on a line over the hours of the week: each
/// entry in its project's colour.
class _DayBar extends StatelessWidget {
  const _DayBar(this.entries, {required this.hours});

  final List<TimeEntry> entries;
  final _HoursOf hours;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 8,
        width: double.infinity,
        child: CustomPaint(
          painter: _DayBarPainter(
            track: context.colors.borderSubtle01,
            parts: [
              for (final entry in entries)
                (
                  (entry.start - hours.from) / (hours.to - hours.from),
                  (entry.end - hours.from) / (hours.to - hours.from),
                  _projectColor(context, entry.project),
                ),
            ],
            direction: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _DayBarPainter extends CustomPainter {
  const _DayBarPainter({
    required this.track,
    required this.parts,
    required this.direction,
  });

  final Color track;

  /// From where to where, in shares of the line, and in which colour.
  final List<(double, double, Color)> parts;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    void line(double from, double to, Color color, [double inset = 0]) =>
        canvas.drawRect(
          Rect.fromLTRB(from, inset, to, size.height - inset),
          Paint()..color = color,
        );
    // The hours are a rule, the work on it a block.
    line(0, size.width, track, size.height / 2 - 1);
    for (final (i, (from, to, color)) in parts.indexed) {
      var start = from * size.width, end = to * size.width;
      // Two that follow each other are told apart.
      if (i + 1 < parts.length && parts[i + 1].$1 - to < .01) end -= 1.5;
      end = math.max(end, start + size.height);
      if (direction == TextDirection.rtl) {
        (start, end) = (size.width - end, size.width - start);
      }
      line(start, end, color);
    }
  }

  @override
  bool shouldRepaint(_DayBarPainter old) =>
      track != old.track ||
      direction != old.direction ||
      !listEquals(parts, old.parts);
}

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: StintTitle(
                w.weekRange(c.week),
                style: context.type.heading03,
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
          ),
          _Tool.turning(
            RawGlyph.chevronStart,
            label: w.previousWeek,
            onPressed: () => c.shiftWeek(-1),
          ),
          _Tool.turning(
            RawGlyph.chevronEnd,
            label: w.nextWeek,
            onPressed: () => c.shiftWeek(1),
          ),
        ],
      ),
    );
  }
}

/// What the week comes to, and how much of its target that is.
class _WeekTotal extends StatelessWidget {
  const _WeekTotal();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, type = context.type;
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final figure = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(w.weekTotal, style: context.kit.text(context).heading),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(w.duration(total), maxLines: 1, style: type.heading06),
          ),
        ],
      ),
    );
    final way = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Facts([w.ofTarget(total, target), w.toTarget(total, target)]),
        _DaysOfTarget(
          names: [for (var i = 0; i < 7; i++) w.weekday(addDays(c.week, i))],
          minutes: c.dailyMinutes(c.week),
          target: target,
        ),
      ],
    );
    return CarbonCard(
      child: context.workspace.wide && !largeText(context)
          ? Row(
              spacing: 32,
              children: [
                figure,
                Expanded(child: way),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [figure, way],
            ),
    );
  }
}

/// How the week's target fills, day by day.
class _DaysOfTarget extends StatelessWidget {
  const _DaysOfTarget({
    required this.names,
    required this.minutes,
    required this.target,
  });

  final List<String> names;
  final List<int> minutes;
  final int target;

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.colors;
    final whole = math.max(
      1,
      math.max(target, minutes.fold(0, (a, b) => a + b)),
    );
    var at = 0;
    return SizedBox(
      height: 8,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              painter: _DayBarPainter(
                track: c.borderSubtle01,
                parts: [
                  for (final part in minutes)
                    if (part > 0)
                      (
                        at / whole,
                        (at += part) / whole,
                        context.colors.interactive,
                      ),
                ],
                direction: Directionality.of(context),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    label: name,
                    value: w.duration(minutes[i]),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The time sheet as a table: a row for each day with when its work was done, its
/// entries under it.
class _WeekTable extends StatefulWidget {
  const _WeekTable();

  @override
  State<_WeekTable> createState() => _WeekTableState();
}

class _WeekTableState extends State<_WeekTable> {
  /// Whether the week goes from its first day on.
  bool _up = false;

  static const shares = [5, 3, 3, 2];

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week;
    final hours = _HoursOf(c, week), type = context.type;
    final days = c.daysWorked(week)
      ..sort((a, b) => _up ? a.compareTo(b) : b.compareTo(a));
    Widget line(String words, {bool end = false, TextStyle? style}) => Text(
      words,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: end ? TextAlign.end : null,
      style: style ?? type.bodyCompact01,
    );
    Widget row(List<Widget> cells, {List<int> shares = shares}) =>
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Cells(shares, cells: cells),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TableHead(
          shares,
          columns: [
            _Column(
              w.date,
              sorted: _up,
              onSort: () => setState(() => _up = !_up),
            ),
            _Column(w.project),
            _Column(w.timeOfDay),
            _Column(w.total, end: true),
          ],
        ),
        RawAccordion<DateTime>(
          expanded: c.openDays(week, all: true),
          onExpansionChanged: (days) => c.unfoldDays(week, days),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              for (final day in days)
                ColoredBox(
                  color: context.colors.layer01,
                  child: RawDisclosure(
                    key: ValueKey(day),
                    value: day,
                    heading: true,
                    motion: const RawMotion.timed(
                      duration: CarbonMotion.moderate01,
                      curve: CarbonMotion.standardCurve,
                    ),
                    headerBuilder: (context, details) => RawButton(
                      onPressed: details.toggle,
                      semanticLabel: [
                        w.dayHeading(day),
                        w.duration(hours.minutesOn(day)),
                      ].join(w.listSeparator),
                      excludeSemantics: true,
                      builder: (context, states, _) => _Lit(
                        states,
                        // The bar runs under two columns; the row has the gap of
                        // both.
                        child: row(
                          shares: const [5, 6, 0, 2],
                          [
                            Row(
                              // As in a list's row: the timer stands over it.
                              spacing: 14,
                              children: [
                                // Where the marks of its entries stand.
                                SizedBox(
                                  width: 24,
                                  child: RotationTransition(
                                    turns: Tween<double>(
                                      begin: 0,
                                      end: .5,
                                    ).animate(details.animation),
                                    child: CarbonIcon(
                                      CarbonIcons.chevronDown,
                                      size: 16,
                                      color: context.colors.iconPrimary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: line(
                                    w.dayHeading(day),
                                    style: type.headingCompact01,
                                  ),
                                ),
                              ],
                            ),
                            _DayBar(hours.on(day), hours: hours),
                            const SizedBox.shrink(),
                            line(
                              w.duration(hours.minutesOn(day)),
                              end: true,
                              style: type.headingCompact01,
                            ),
                          ],
                        ),
                      ),
                    ),
                    bodyBuilder: (context, details) => SizeTransition(
                      sizeFactor: details.animation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final entry in hours.on(day)) ...[
                            const _Rule(),
                            MergeSemantics(
                              child: row([
                                Row(
                                  spacing: 14,
                                  children: [
                                    ExcludeSemantics(
                                      child: _ProjectMark(
                                        entry.project,
                                        size: 24,
                                      ),
                                    ),
                                    Expanded(child: line(w.text(entry.note))),
                                  ],
                                ),
                                line(c.projectName(entry.project)),
                                line(w.timeRange(entry)),
                                line(
                                  w.duration(entry.end - entry.start),
                                  end: true,
                                ),
                              ]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The week's days, each with when its work was done and what it comes to, and
/// its entries unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    if (c.entriesFor(c.week).isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    final large = largeText(context);
    if (context.isPhone || large) return _folds(context);
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth >= 640 ? const _WeekTable() : _folds(context),
    );
  }

  Widget _folds(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final week = c.week, hours = _HoursOf(c, week);
    final large = largeText(context);
    final quiet = kit.text(context).small;
    final days = c.daysWorked(week);
    final names = [
      for (final day in days)
        textWidth(context, w.dayHeading(day), context.type.headingCompact01),
    ];
    final name = names.reduce(math.max).ceilToDouble();
    final most = [
      for (final day in days)
        textWidth(context, w.duration(hours.minutesOn(day)), quiet),
    ].reduce(math.max).ceilToDouble();
    return CarbonAccordion(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days.cast<DateTime>()),
      children: [
        for (final day in days)
          CarbonDisclosure(
            value: day,
            title: large
                // Large text gives a day's length a line of its own.
                ? Text(
                    '${w.dayHeading(day)}\n${w.duration(hours.minutesOn(day))}',
                  )
                : LayoutBuilder(
                    builder: (context, box) {
                      final total = SizedBox(
                        width: most,
                        child: Text(
                          w.duration(hours.minutesOn(day)),
                          textAlign: TextAlign.end,
                          style: quiet,
                        ),
                      );
                      return Row(
                        children: [
                          SizedBox(
                            width: math.min(name, box.maxWidth - most - 12),
                            child: Text(
                              w.dayHeading(day),
                              style: context.type.headingCompact01,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Of one length, over the same hours.
                          Expanded(
                            child: box.maxWidth < name + most + 60
                                ? const SizedBox.shrink()
                                : _DayBar(hours.on(day), hours: hours),
                          ),
                          if (box.maxWidth >= name + most + 60)
                            const SizedBox(width: 12),
                          total,
                        ],
                      );
                    },
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in hours.on(day))
                  _EntryLine(entry, whole: !large && context.workspace.wide),
              ],
            ),
          ),
      ],
    );
  }
}

/// An entry: what was done, for which project and when; [whole], in one line
/// with a column for each.
class _EntryLine extends StatelessWidget {
  const _EntryLine(this.entry, {required this.whole});

  final TimeEntry entry;
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final large = largeText(context), quiet = kit.text(context).small;
    final length = w.duration(entry.end - entry.start);
    final project = c.projectName(entry.project), when = w.timeRange(entry);
    return CarbonListTile(
      showChevron: false,
      style: CarbonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: whole ? 3 : 8),
        ),
      ),
      leading: kit.projectMark(context, entry.project, small: true),
      title: whole
          ? Row(
              spacing: 16,
              children: [
                Expanded(flex: 3, child: Text(w.text(entry.note))),
                Expanded(flex: 2, child: Text(project, style: quiet)),
                Text(when, style: quiet),
              ],
            )
          : Text(w.text(entry.note)),
      subtitle: whole ? null : Facts([when, project, if (large) length]),
      trailing: large
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(minWidth: whole ? 72 : 0),
              child: Text(
                length,
                textAlign: TextAlign.end,
                style: kit.text(context).small,
              ),
            ),
    );
  }
}
