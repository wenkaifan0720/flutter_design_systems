part of '../stint_liquid_glass_design.dart';

extension _Time on _WorkspaceState {
  /// The week's entries, or what everybody's week went into.
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      timed: true,
      acts: [_SignKey(StudioSign.add, label: w.addEntry, onPressed: addTime), ?searchAct],
      switches: StudioViews(
        label: w.time,
        names: [for (final view in TimeView.values) w.timeView(view)],
        open: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      ),
      body: WhenReady(
        this,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (beside) const _TimerCard(),
            const SizedBox(height: 6),
            const _WeekLine(),
            if (view == TimeView.report) WeekReport(c.week, wide: !context.isPhone) else const _Columns(first: _WeekTotal(), second: _EntryDays()),
          ],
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
    final c = context.crew.c, w = c.words;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _PlainKey(CupertinoIcons.chevron_back, label: w.previousWeek, onPressed: () => c.shiftWeek(-1)),
        // On a phone the keys stand at its sides, elsewhere beside the words, which keep their width from week to week.
        Flexible(
          fit: context.isPhone ? FlexFit.tight : FlexFit.loose,
          child: Container(
            constraints: BoxConstraints(minWidth: context.isPhone ? 0 : MediaQuery.textScalerOf(context).scale(170)),
            child: Semantics(
            header: true,
            child: Text(
              // Between the keys, large text has room for the month once.
              w.weekRange(c.week, compact: MediaQuery.textScalerOf(context).scale(10) > 15),
              semanticsLabel: w.weekRange(c.week),
              textAlign: TextAlign.center,
              style: context.kit.text(context).name,
            ),
          ),
          ),
        ),
        _PlainKey(CupertinoIcons.chevron_forward, label: w.nextWeek, onPressed: () => c.shiftWeek(1)),
      ],
    );
  }
}

/// The week's hours against its target, and each day's under them.
class _WeekTotal extends StatelessWidget {
  const _WeekTotal();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context), week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget, progress = c.weekProgress;
    // With large text a phone has room for the letters that tell the days apart.
    final letters = context.isPhone && MediaQuery.textScalerOf(context).scale(10) > 15;
    final all = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          MergeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              children: [
                Text(w.duration(total), style: text.title),
                Text(w.toTarget(total, target), style: text.quiet),
              ],
            ),
          ),
          ExcludeSemantics(child: GlassGauge(value: progress.hours, max: progress.scale, semanticLabel: w.weekTarget)),
          const SizedBox(height: 4),
          _DayBars(
            label: w.logged,
            names: letters ? w.weekdayLetters : [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
            spoken: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
            minutes: c.dailyMinutes(week),
          ),
        ],
      );
    if (context.isPhone) return _Card(room: 6, child: all);
    return _Section(
      title: w.weekTotal,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: all),
    );
  }
}

/// The hours of a few days.
class _DayBars extends StatelessWidget {
  const _DayBars({required this.label, required this.names, this.spoken, required this.minutes});

  final String label;
  final List<String> names;
  final List<String>? spoken;
  final List<int> minutes;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return SizedBox(
      // The words round the plot grow, the plot stays.
      height: 90 + MediaQuery.textScalerOf(context).scale(60),
      child: GlassBarChart(
        semanticLabel: [
          label,
          for (final (i, name) in (spoken ?? names).indexed) '$name ${w.duration(minutes[i])}',
        ].join(w.listSeparator),
        categories: names,
        series: [
          GlassChartSeries(label: label, values: [for (final minutes in minutes) minutes / 60]),
        ],
        valueFormat: RawChartValueFormat.custom((hours, _, _) => w.duration((hours * 60).round())),
      ),
    );
  }
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatefulWidget {
  const _EntryDays();

  @override
  State<_EntryDays> createState() => _EntryDaysState();
}

class _EntryDaysState extends State<_EntryDays> {
  /// A day's fold, so that one the time sheet opens, the day of an entry just added, unfolds where it stands.
  final _folds = <DateTime, ExpansibleController>{};

  @override
  void dispose() {
    for (final fold in _folds.values) {
      fold.dispose();
    }
    super.dispose();
  }

  ExpansibleController _fold(DateTime day, {required bool open}) {
    final fold = _folds.putIfAbsent(day, () {
      final fold = ExpansibleController();
      if (open) fold.expand();
      return fold;
    });
    if (fold.isExpanded != open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || fold.isExpanded == open) return;
        open ? fold.expand() : fold.collapse();
      });
    }
    return fold;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week, all = !context.isPhone, kit = context.kit, text = kit.text(context);
    final days = c.daysWorked(week), open = c.openDays(week, all: all), daily = c.dailyMinutes(week);
    if (days.isEmpty) return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    return GlassListSection(
      margin: EdgeInsets.zero,
      header: Text(w.entries),
      children: [
        for (final day in days)
          GlassDisclosure(
            key: ValueKey('day-${day.toIso8601String()}'),
            controller: _fold(day, open: open.contains(day)),
            initiallyExpanded: open.contains(day),
            onExpansionChanged: (on) => c.unfoldDays(week, on ? {...c.openDays(week, all: all), day} : ({...c.openDays(week, all: all)}..remove(day))),
            title: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text(w.dayHeading(day)),
                  Text(w.duration(daily[day.weekday - 1]), style: TextStyle(color: text.faint)),
                ],
              ),
            ),
            children: [
              for (final entry in c.entriesFor(week).where((entry) => entry.date == day))
                GlassListRow(
                  title: Text(w.text(entry.note)),
                  subtitle: Text('${w.timeRange(entry)}${w.dot}${c.projectName(entry.project)}'),
                  additionalInfo: Text(w.duration(entry.end - entry.start)),
                ),
            ],
          ),
      ],
    );
  }
}

/// The report's figures beside each other, one under another where a word has no room.
class _Figures extends StatelessWidget {
  const _Figures(this.figures);

  final List<StudioFigure> figures;

  @override
  Widget build(BuildContext context) {
    final w = context.words, kit = context.kit;
    if (context.isPhone) {
      final text = kit.text(context);
      return kit.list(
        context,
        rows: [
          for (final figure in figures)
            // Heard as the figure, then what it is beside.
            Padding(
              padding: _inset(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RawBesideOrUnder(
                    spacing: 12,
                    end: Text(figure.value ?? w.duration(figure.minutes!), style: text.title),
                    child: Text(figure.label, style: text.row),
                  ),
                  if (figure.change != 0)
                    Text('${figure.change > 0 ? '+' : '−'}${w.duration(figure.change.abs())} ${w.weekBefore}', textAlign: TextAlign.end, style: text.quiet),
                ],
              ),
            ),
        ],
      );
    }
    final cards = [
      for (final figure in figures)
        GlassStat(
          label: figure.label,
          value: figure.value ?? w.duration(figure.minutes!),
          change: figure.change == 0 ? null : w.duration(figure.change.abs()),
          trend: figure.change == 0
              ? null
              : figure.change > 0
              ? RawStatTrend.up
              : RawStatTrend.down,
          comparison: figure.change == 0 ? null : figure.beside,
          footnote: figure.change == 0 ? figure.note : null,
          shadow: false,
          padding: GlassDevice.of(context) == GlassDevice.desktop ? null : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: largeText(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: cards)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            ),
    );
  }
}

/// A line for each teammate, a column for each project.
class _HoursTable extends StatelessWidget {
  const _HoursTable({required this.label, required this.projects, required this.rows});

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    const strong = TextStyle(fontWeight: FontWeight.w600);
    Widget figure(int minutes, {bool all = false}) => Text(minutes == 0 ? '–' : w.duration(minutes), style: all ? strong : null);
    return Semantics(
      label: label,
      container: true,
      explicitChildNodes: true,
      child: GlassTable(
        background: false,
        columns: [
          GlassTableColumn(label: _ColumnTitle(w.name)),
          for (final project in projects) GlassTableColumn(label: _ColumnTitle(c.projectName(project))),
          GlassTableColumn(label: _ColumnTitle(w.total)),
        ],
        rows: [
          for (final (who, minutes) in rows)
            GlassTableRow(
              key: ValueKey(who),
              cells: [Text(c.personName(who)), for (final minutes in minutes) figure(minutes), figure(sum(minutes), all: true)],
            ),
          GlassTableRow(
            key: const ValueKey('all'),
            cells: [
              Text(w.everybody, style: strong),
              for (final i in projects.indexed) figure(sum([for (final (_, minutes) in rows) minutes[i.$1]]), all: true),
              figure(sum([for (final (_, minutes) in rows) sum(minutes)]), all: true),
            ],
          ),
        ],
      ),
    );
  }
}
