part of '../stint_cyberdeck.dart';

/// A row of a section, told whether a rule runs under it.
typedef _Row = Widget Function(bool rule);

extension _Today on _WorkspaceState {
  /// The separator inside a meta line: a middle dot, or in Arabic the Arabic
  /// comma, because a middle dot beside Arabic-Indic figures reads as a zero.
  String get _sep => w.arabic ? '، ' : ' · ';

  /// The separator inside a list or timer meta line. At 200% text such a
  /// line wraps anyway, so its two parts take a line each rather than one
  /// breaking at the separator.
  String get _metaSep =>
      MediaQuery.textScalerOf(context).scale(1) >= 1.5 ? '\n' : _sep;

  /// A section's index, two figures in the app's digits: 01, 02…
  String index(int n) => n < 10 ? '${w.number(0)}${w.number(n)}' : w.number(n);

  Widget today() => CyberdeckScreen(
    topBar: CyberdeckAppBar(
      title: Text(w.today),
      actions: [
        glyphKey(LucideIcons.circleQuestionMark, w.takeTour, takeTour),
        KeyedSubtree(key: commandSpot, child: command),
      ],
    ),
    maxWidth: _measure,
    body: dataBody(
      () => LayoutBuilder(
        builder: (ctx, box) {
          final scale = MediaQuery.textScalerOf(ctx).scale(1);
          final wide = box.maxWidth >= 590 * scale;
          final tasks = c.todayTasks;
          // The plan in Maya's order: a row moves by its grip, a long press
          // anywhere on it, or Alt and an arrow.
          final plan = _Section(
            key: const ValueKey('today-plan-face'),
            header: w.todaysPlan,
            index: index(1),
            rows: [
              (rule) => FocusTraversalGroup(
                key: const ValueKey('today-plan'),
                child: tasks.isEmpty
                    ? _plain(w.noTasksToday, rule)
                    : StintGripList(
                        builder: (row) => CyberdeckReorderableList<Task>(
                          items: tasks,
                          labelOf: (task) => w.text(task.title),
                          onReorder: c.movePlan,
                          itemBuilder: (_, task, _) =>
                              row((beside) => _planRow(task, beside)),
                        ),
                      ),
              ),
              (rule) => CyberdeckListTile(
                leading: const _Lead(
                  key: ValueKey('today-plan-lead-all'),
                  child: Icon(LucideIcons.listChecks),
                ),
                title: Text(w.viewTasks),
                subtitle: tasks.isEmpty
                    ? null
                    : Text(
                        w.progress(
                          tasks.where((t) => t.done).length,
                          tasks.length,
                        ),
                      ),
                showRule: rule,
                onTap: () => go(Place.tasks),
              ),
            ],
          );
          final entries = c.todayBlocks;
          final blocks = _Section(
            key: const ValueKey('today-blocks'),
            header: w.timeBlocks,
            index: index(wide ? 3 : 2),
            rows: [
              if (entries.isEmpty) (rule) => _plain(w.noBlocks, rule),
              for (final (i, entry) in entries.indexed)
                (rule) => _block(entry, i, rule),
              (rule) => CyberdeckListTile(
                leading: const _Lead(child: Icon(LucideIcons.clock3)),
                title: Text(w.seeTime),
                showRule: rule,
                onTap: () => go(Place.time),
              ),
            ],
          );
          final upcoming = c.laterThisWeek;
          final later = _Section(
            key: const ValueKey('today-later'),
            header: w.laterThisWeek,
            index: index(wide ? 4 : 5),
            rows: [
              if (upcoming.isEmpty) (rule) => _plain(w.allClear, rule),
              for (final t in upcoming)
                (rule) => CyberdeckListTile(
                  leading: _Lead(
                    key: ValueKey('today-later-lead-${t.id}'),
                    child: const Icon(LucideIcons.calendarDays),
                  ),
                  title: Text(w.text(t.title)),
                  subtitle: Text(
                    '${w.weekday(t.due)}$_metaSep${c.projectName(t.project)}',
                  ),
                  showRule: rule,
                  onTap: () => open(t),
                ),
            ],
          );
          final people = _Section(
            key: const ValueKey('today-team'),
            header: w.teamActivity,
            index: index(wide ? 2 : 3),
            rows: [
              for (final p in team)
                (rule) => CyberdeckListTile(
                  leading: _Avatar(
                    key: ValueKey('today-team-lead-${p.id}'),
                    id: p.id,
                    name: w.text(p.name),
                  ),
                  title: Text(w.text(p.name)),
                  subtitle: Text(switch (c.currentTask(p.id)) {
                    final task? => w.text(task.title),
                    null => w.notTracking,
                  }),
                  showRule: rule,
                ),
            ],
          );
          // The team's last moves down a timeline, newest first.
          final feed = StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (_, time) => _Section(
              header: w.recentActivity,
              index: index(wide ? 5 : 4),
              rows: [
                if (c.data.activity.isEmpty)
                  (rule) => _plain(w.noActivity, rule)
                else
                  (rule) => Padding(
                    padding: const EdgeInsets.all(CyberdeckSpacing.medium),
                    child: CyberdeckTimeline(
                      key: const ValueKey('today-feed'),
                      items: [
                        for (final event in c.data.activity)
                          CyberdeckTimelineItem(
                            title: Text(
                              w.eventAction(event, c.personName(event.person)),
                            ),
                            time: Text(w.timeAgo(event.at, time.data!)),
                            detail: Text(w.text(event.subject)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
          Widget sections(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CyberdeckSpacing.large,
            children: items,
          );
          final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
          final week = KeyedSubtree(key: weekSpot, child: _weekCard());
          return sections([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CyberdeckSpacing.tight,
              children: [
                Text(
                  '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}'
                      .toUpperCase(),
                  style: theme.textTheme.caption.copyWith(
                    color: theme.colors.textMuted,
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(w.greeting, style: theme.textTheme.display),
                ),
              ],
            ),
            if (wide) ...[
              Table(
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                columnWidths: const {
                  1: FixedColumnWidth(CyberdeckSpacing.large),
                },
                children: [
                  TableRow(children: [timer, const SizedBox.shrink(), week]),
                ],
              ),
              _paired(plan, people, together: tasks.isNotEmpty),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.large,
                children: [
                  Expanded(child: sections([blocks, later])),
                  Expanded(child: feed),
                ],
              ),
            ] else ...[
              timer,
              week,
              FocusTraversalGroup(key: planSpot, child: plan),
              blocks,
              people,
              feed,
              later,
            ],
          ]);
        },
      ),
    ),
  );

  Widget _plain(String text, bool rule) =>
      CyberdeckListTile(title: Text(text), showRule: rule);

  /// Two sections side by side: their headings on one line, their frames at
  /// one height when [together]. A day with nothing due keeps its plan to its
  /// own rows rather than a frame as tall as the team's.
  Widget _paired(_Section first, _Section second, {bool together = true}) {
    // Two one-row tables, not one table of two rows: each row still shares
    // one height across both columns, but in a second table row Flutter's
    // table semantics placed the list rows a header's height below where
    // they paint, so a tap through the semantics tree reached the row above.
    Widget row(Widget a, Widget b, {bool level = true}) => Table(
      defaultVerticalAlignment: level
          ? TableCellVerticalAlignment.intrinsicHeight
          : TableCellVerticalAlignment.top,
      columnWidths: const {1: FixedColumnWidth(CyberdeckSpacing.large)},
      children: [
        TableRow(children: [a, const SizedBox.shrink(), b]),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(first.heading(), second.heading()),
        // The frames lay out before they level: the plan's reorderable list
        // is a scroll view, which can't say how tall it would be.
        if (together)
          StintColumns(
            minWidth: 0,
            spacing: CyberdeckSpacing.large,
            children: [
              FocusTraversalGroup(key: planSpot, child: first.frame()),
              second.frame(),
            ],
          )
        else
          row(
            FocusTraversalGroup(key: planSpot, child: first.frame()),
            second.frame(),
            level: false,
          ),
      ],
    );
  }

  Widget _timerCard() {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final latest = c.data.activity.firstOrNull;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Future<void> pick() async {
      final title = active ? w.switchTask : w.startTimer;
      final id = await showCyberdeckDialog<String>(
        context: context,
        builder: (dialog) => CyberdeckDialog(
          title: Text(title),
          actions: [
            CyberdeckButton.text(
              onPressed: () => Navigator.pop(dialog),
              child: Text(w.cancel),
            ),
          ],
          content: Semantics(
            label: title,
            child: CyberdeckCommandPalette(
              autofocus: true,
              hintText: w.search,
              maxHeight: 52 * scale.clamp(1, 1.6) * (scale > 1.4 ? 3 : 5),
              commands: [
                for (final item in choices)
                  RawCommand(
                    label: w.text(item.title),
                    data: item.id,
                    keywords: [c.projectName(item.project)],
                  ),
              ],
              onSelected: (item) => Navigator.pop(dialog, item.data as String),
            ),
          ),
        ),
      );
      if (mounted && id != null) c.track(id);
    }

    Widget clock(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return RepaintBoundary(
        child: Semantics(
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FittedBox(
            alignment: AlignmentDirectional.centerStart,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              key: const ValueKey('today-timer-digits'),
              textDirection: TextDirection.ltr,
              style: type.figure.copyWith(
                fontSize: 44,
                height: 1.1,
                color: active ? colors.text : colors.textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    // The timer is the deck's hero readout: a lamp in the fill ink while
    // it runs, the task in condensed capitals, the clock in big figures.
    final readout = CyberdeckCard(
      key: const ValueKey('today-timer-well'),
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: CyberdeckSpacing.small,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CyberdeckSpacing.tight,
            children: [
              Row(
                spacing: CyberdeckSpacing.small,
                children: [
                  _Lamp(
                    key: const ValueKey('today-timer-lamp'),
                    lit: active,
                    size: 10 * scale.clamp(1, 1.35),
                  ),
                  Flexible(
                    child: Text(
                      (active ? w.runningTimer : w.stoppedTimer).toUpperCase(),
                      key: const ValueKey('today-timer-label'),
                      style: type.caption.copyWith(
                        color: active ? colors.text : colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.heading.copyWith(
                  color: active ? colors.text : colors.textMuted,
                ),
              ),
              if (active)
                Text(
                  '${c.projectName(task.project)}$_metaSep${w.since(timer.start)}',
                  style: type.secondary,
                )
              else if (latest != null &&
                  latest.kind == ActivityKind.logged &&
                  latest.person == 'maya')
                Text(
                  w.eventAction(latest, c.personName(latest.person)),
                  style: type.secondary,
                )
              else if (choices.isEmpty)
                Text(w.noTimerTasks, style: type.secondary),
              if (active)
                StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(minutes: 1)),
                  initialData: c.repository.now(),
                  builder: (_, time) => switch (c.estimateAt(time.data!)) {
                    final spent? => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          CyberdeckProgressBar(
                            value: (spent.spent / spent.estimate).clamp(
                              0.0,
                              1.0,
                            ),
                            semanticLabel: w.againstEstimate,
                          ),
                          Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.secondary,
                          ),
                        ],
                      ),
                    ),
                    null => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
          timer == null
              ? clock(c.repository.now())
              : StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(seconds: 1)),
                  initialData: c.repository.now(),
                  builder: (_, time) => clock(time.data!),
                ),
        ],
      ),
    );
    return LayoutBuilder(
      key: const ValueKey('today-timer-card'),
      builder: (ctx, box) {
        // Stop is the fill key, the one main action while the clock runs;
        // Switch task is an outlined key beside it.
        final stop = CyberdeckButton.primary(
          key: const ValueKey('today-action-first'),
          icon: const Icon(LucideIcons.square),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = CyberdeckButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(LucideIcons.arrowLeftRight),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(
                first: stop,
                second: change,
                spacing: CyberdeckSpacing.small,
                runSpacing: CyberdeckSpacing.small,
              )
            : CyberdeckButton.primary(
                icon: const Icon(LucideIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CyberdeckSpacing.medium,
          children: [
            Flexible(
              fit: box.hasBoundedHeight ? FlexFit.tight : FlexFit.loose,
              child: readout,
            ),
            buttons,
          ],
        );
      },
    );
  }

  Widget _weekCard() {
    final monday = mondayOf(studyToday);
    final minutes = c.totalMinutes(monday), daily = c.dailyMinutes(monday);
    return LayoutBuilder(
      builder: (ctx, box) {
        final scale = MediaQuery.textScalerOf(ctx).scale(1);
        final width = box.maxWidth / scale;
        final count = w.number(c.openTasks.length), hours = w.duration(minutes);
        // Each reading is a cut tile: its measure in capitals over its
        // figure. Pressed, it opens the place the figure comes from.
        final open = _Stat(
          key: const ValueKey('today-stat-tasks'),
          icon: LucideIcons.listChecks,
          label: w.openTasks,
          value: count,
          onTap: () => go(Place.tasks),
        );
        final logged = _Stat(
          key: const ValueKey('today-stat-hours'),
          icon: LucideIcons.clock3,
          label: w.hoursThisWeek,
          value: hours,
          onTap: () => go(Place.time),
        );
        final chart = _DeckWeek(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CyberdeckSpacing.medium,
          children: [
            // Two tiles of one row; at large text in a phone's column each
            // takes the row, so neither reading is cut.
            if (scale >= 1.5 && width < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.small,
                children: [open, logged],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CyberdeckSpacing.small,
                  children: [
                    Expanded(child: open),
                    Expanded(child: logged),
                  ],
                ),
              ),
            if (box.hasBoundedHeight)
              Expanded(child: chart)
            else
              SizedBox(height: 148 * scale.clamp(1, 1.5), child: chart),
          ],
        );
      },
    );
  }

  /// A row of the plan, with the width its list keeps beside it.
  Widget _planRow(Task task, double beside) {
    final tracking = c.data.timer?.taskId == task.id;
    final project = c.projectName(task.project);
    final title = w.text(task.title);
    // The list's own padding round its rows.
    const h = CyberdeckSpacing.medium, v = CyberdeckSpacing.small;
    return StintRow(
      reach: EdgeInsetsDirectional.fromSTEB(beside - h, v, h, v),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: CyberdeckListTile(
            title: Text(
              title,
              style: task.done
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: theme.colors.textMuted,
                    )
                  : null,
            ),
            subtitle: Text(project),
            showRule: false,
            onTap: () => c.changeTasks([task.id], done: !task.done),
            // A row's own padding, past the grip.
            style: CyberdeckStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  CyberdeckSpacing.regular + beside - h,
                  v + CyberdeckSpacing.small + 2,
                  CyberdeckSpacing.regular + h,
                  v + CyberdeckSpacing.small + 2,
                ),
              ),
            ),
            leading: ExcludeSemantics(
              child: _Lead(
                key: ValueKey('today-plan-lead-${task.id}'),
                child: CyberdeckCheckIndicator(
                  value: task.done,
                  states: const <WidgetState>{},
                ),
              ),
            ),
            // The running task's own lamp, lit at the row's end, and said.
            trailing: tracking
                ? Semantics(
                    label: w.runningTimer,
                    child: const _Lamp(
                      key: ValueKey('today-plan-running'),
                      lit: true,
                      size: 10,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _block(TimeEntry entry, int index, bool rule) => CyberdeckListTile(
    leading: _Lead(
      key: ValueKey('today-blocks-lead-$index'),
      child: _ProjectMark(project: entry.project),
    ),
    title: Text(w.text(entry.note)),
    subtitle: Text(
      '${w.timeRange(entry)}$_metaSep${c.projectName(entry.project)}',
    ),
    showRule: rule,
  );
}

/// The widest Today, Time and Settings stand under their top bar.
const double _measure = 1136;

/// A row's leading mark, centred in a square of one width, so a section's
/// glyphs and marks share their centre line.
class _Lead extends StatelessWidget {
  const _Lead({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: Center(
      child: IconTheme.merge(data: const IconThemeData(size: 18), child: child),
    ),
  );
}

/// A project's mark: a small cut square in one of the palette's three inks,
/// the open studio in the fill, the field guide in the line, the workshops
/// in the mark.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final colors = CyberdeckTheme.of(context).colors;
    final ink = switch (projects.indexWhere((p) => p.id == project) % 3) {
      0 => colors.fill,
      1 => colors.line,
      _ => colors.mark,
    };
    return SizedBox.square(
      dimension: 14,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: ink,
          shape: BeveledRectangleBorder(
            side: BorderSide(color: colors.edge),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
    );
  }
}

/// A status lamp: a flat square, dark while off, a block of the fill ink
/// while its timer runs.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit, required this.size});
  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = CyberdeckTheme.of(context).colors;
    return AnimatedContainer(
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : RawMotion.durationOf(CyberdeckTheme.of(context).motion.toggle),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: lit ? colors.fill : colors.well,
        border: Border.all(color: lit ? colors.fillEdge : colors.edge),
      ),
    );
  }
}

/// A reading on a cut tile: its measure in capitals over its figure; a tap
/// opens where the figure comes from.
class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });
  final IconData icon;
  final String label, value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final type = theme.textTheme;
    return CyberdeckCard(
      onTap: onTap,
      semanticLabel: '$label, $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CyberdeckSpacing.tight,
        children: [
          Row(
            spacing: CyberdeckSpacing.small,
            children: [
              Icon(icon, size: 16, color: theme.colors.textMuted),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: type.caption.copyWith(color: theme.colors.textMuted),
                ),
              ),
            ],
          ),
          // The timer is the figure Today leads with; a stat reads a step
          // under it, so a narrow column keeps its value on one line.
          Text(
            value,
            style: type.title.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// A Today section: its numbered heading over its rows in one data frame,
/// so a pair can stand its two frames at one height.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.header,
    required this.index,
    required this.rows,
  });
  final String header, index;
  final List<_Row> rows;

  Widget heading() =>
      CyberdeckSectionHeader(title: Text(header), index: Text(index));

  /// The frame alone, keyed as the section when [keyed], for a pair under
  /// its own headings; in a pair's row it takes the row's height.
  Widget frame({bool keyed = true}) => CyberdeckDataFrame(
    key: keyed ? key : null,
    children: [for (final (i, row) in rows.indexed) row(i < rows.length - 1)],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [heading(), frame(keyed: false)],
  );
}

/// The week's hours in a cut tile: each day a slot, its hours a flat block
/// risen in it in the mark ink, today's in the fill.
class _DeckWeek extends StatelessWidget {
  const _DeckWeek({
    required this.words,
    required this.daily,
    required this.narrow,
  });
  final StintWords words;
  final List<int> daily;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final colors = theme.colors, week = mondayOf(studyToday);
    // The scale the week's own: whole steps over its longest day, not a
    // fixed working day a light week sits low under.
    final maximum = daily.fold(0, (a, b) => a > b ? a : b);
    final scale = maximum <= 0
        ? 60
        : (RawLinearScale.nice(
                    min: 0,
                    max: maximum / 60,
                    start: 0,
                    end: 1,
                    tickCount: 2,
                    includeZero: true,
                  ).max *
                  60)
              .round();
    return CyberdeckCard(
      key: const ValueKey('today-chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.tight,
        children: [
          Text(
            words.duration(scale),
            style: theme.textTheme.mono.copyWith(color: colors.textMuted),
          ),
          Expanded(
            child: Row(
              key: const ValueKey('today-chart-plot'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, minutes) in daily.indexed)
                  Expanded(
                    child: Semantics(
                      label:
                          '${words.weekday(addDays(week, i))}, ${words.duration(minutes)}',
                      excludeSemantics: true,
                      child: Column(
                        spacing: CyberdeckSpacing.small,
                        children: [
                          Expanded(
                            child: _DaySlot(
                              key: ValueKey('today-day-slot-$i'),
                              share: minutes / scale,
                              today: addDays(week, i) == studyToday,
                            ),
                          ),
                          Text(
                            (narrow
                                ? words.weekdayNarrow(addDays(week, i))
                                : words.weekdayShort(addDays(week, i))),
                            key: ValueKey('today-day-label-$i'),
                            style: theme.textTheme.caption.copyWith(
                              letterSpacing: 0,
                              color: addDays(week, i) == studyToday
                                  ? colors.text
                                  : colors.textMuted,
                            ),
                            maxLines: 1,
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

/// One day's slot: a narrow well, its hours a flat block risen in it from
/// the foot. A day with no hours leaves the well empty.
class _DaySlot extends StatelessWidget {
  const _DaySlot({super.key, required this.share, required this.today});
  final double share;
  final bool today;

  static const double _width = 14;

  @override
  Widget build(BuildContext context) {
    final colors = CyberdeckTheme.of(context).colors;
    // The hours a column of the fill text colour edged in the colour that
    // holds it, as the deck's bar chart draws its first series; today in the
    // focus block's colour, at a tone that reads 3:1 on the well's floor.
    final ink = today
        ? RawPalette.readableTone(colors.focus, on: [colors.well], ratio: 3.1)
        : colors.fill;
    return Center(
      child: SizedBox(
        width: _width,
        child: LayoutBuilder(
          builder: (_, box) => DecoratedBox(
            decoration: BoxDecoration(
              color: colors.well,
              border: Border.all(color: colors.rule),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: share <= 0
                  ? const SizedBox(width: _width)
                  : SizedBox(
                      width: _width,
                      height: (box.maxHeight * share).clamp(
                        _width,
                        box.maxHeight,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: ink,
                          border: today
                              ? null
                              : Border.all(color: colors.fillEdge, width: 1.5),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
