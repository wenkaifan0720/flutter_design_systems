part of '../stint_sketch.dart';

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

  Widget today() => SketchScreen(
    topBar: SketchAppBar(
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
                        builder: (row) => SketchReorderableList<Task>(
                          items: tasks,
                          labelOf: (task) => w.text(task.title),
                          onReorder: c.movePlan,
                          itemBuilder: (_, task) =>
                              row((grip) => _planRow(task, grip)),
                        ),
                      ),
              ),
              (rule) => SketchListTile(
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
              (rule) => SketchListTile(
                leading: const _Lead(child: Icon(LucideIcons.clock3)),
                title: Text(w.seeTime),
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
                (rule) => SketchListTile(
                  leading: _Lead(
                    key: ValueKey('today-later-lead-${t.id}'),
                    child: const Icon(LucideIcons.calendarDays),
                  ),
                  title: Text(w.text(t.title)),
                  subtitle: Text(
                    '${w.weekday(t.due)}$_metaSep${c.projectName(t.project)}',
                  ),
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
                (rule) => SketchListTile(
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
                    padding: const EdgeInsets.all(SketchSpacing.medium),
                    child: SketchTimeline(
                      key: const ValueKey('today-feed'),
                      entries: [
                        for (final event in c.data.activity)
                          SketchTimelineEntry(
                            title: w.eventAction(
                              event,
                              c.personName(event.person),
                            ),
                            time: w.timeAgo(event.at, time.data!),
                            body: w.text(event.subject),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
          Widget sections(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SketchSpacing.large,
            children: items,
          );
          final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
          final week = KeyedSubtree(key: weekSpot, child: _weekCard());
          return sections([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SketchSpacing.tight,
              children: [
                Text(
                  '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
                  style: theme.textTheme.labelSmall.copyWith(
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
                columnWidths: const {1: FixedColumnWidth(SketchSpacing.large)},
                children: [
                  TableRow(children: [timer, const SizedBox.shrink(), week]),
                ],
              ),
              _paired(plan, people, together: tasks.isNotEmpty),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: SketchSpacing.large,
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

  Widget _plain(String text, bool rule) => SketchListTile(title: Text(text));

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
      columnWidths: const {1: FixedColumnWidth(SketchSpacing.large)},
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
            spacing: SketchSpacing.large,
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
      final id = await showSketchDialog<String>(
        context: context,
        builder: (dialog) => SketchDialog(
          title: Text(title),
          actions: [
            SketchButton.text(
              onPressed: () => Navigator.pop(dialog),
              child: Text(w.cancel),
            ),
          ],
          content: Semantics(
            label: title,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 52 * scale.clamp(1, 1.6) * (scale > 1.4 ? 4 : 6),
              ),
              child: SketchCommandPalette(
                autofocus: true,
                hintText: w.search,
                commands: [
                  for (final item in choices)
                    SketchCommand(
                      label: w.text(item.title),
                      keywords: [c.projectName(item.project)],
                      onPressed: () => Navigator.pop(dialog, item.id),
                    ),
                ],
              ),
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

    // The timer is the page's featured card: a lamp filled in the accent
    // while it runs, the task in the hand, the clock in big figures.
    final readout = SketchCard(
      key: const ValueKey('today-timer-well'),
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: SketchSpacing.small,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SketchSpacing.tight,
            children: [
              Row(
                spacing: SketchSpacing.small,
                children: [
                  _Lamp(
                    key: const ValueKey('today-timer-lamp'),
                    lit: active,
                    size: 10 * scale.clamp(1, 1.35),
                  ),
                  Flexible(
                    child: Text(
                      active ? w.runningTimer : w.stoppedTimer,
                      key: const ValueKey('today-timer-label'),
                      style: type.labelSmall.copyWith(
                        color: active ? colors.text : colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.title.copyWith(
                  color: active ? colors.text : colors.textMuted,
                ),
              ),
              if (active)
                Text(
                  '${c.projectName(task.project)}$_metaSep${w.since(timer.start)}',
                  style: type.bodySmall,
                )
              else if (latest != null &&
                  latest.kind == ActivityKind.logged &&
                  latest.person == 'maya')
                Text(
                  w.eventAction(latest, c.personName(latest.person)),
                  style: type.bodySmall,
                )
              else if (choices.isEmpty)
                Text(w.noTimerTasks, style: type.bodySmall),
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
                          SketchProgressBar(
                            value: (spent.spent / spent.estimate).clamp(
                              0.0,
                              1.0,
                            ),
                            semanticLabel: w.againstEstimate,
                          ),
                          Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.bodySmall,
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
        // Stop is the primary key, the one main action while the clock runs;
        // Switch task is an outlined key beside it.
        final stop = SketchButton.primary(
          key: const ValueKey('today-action-first'),
          icon: const Icon(LucideIcons.square),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = SketchButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(LucideIcons.arrowLeftRight),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(
                first: stop,
                second: change,
                spacing: SketchSpacing.small,
                runSpacing: SketchSpacing.small,
              )
            : SketchButton.primary(
                icon: const Icon(LucideIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SketchSpacing.medium,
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
        // Each reading is a card: its measure over its figure. Pressed, it
        // opens the place the figure comes from.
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
        final chart = _WeekHours(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SketchSpacing.medium,
          children: [
            // Two tiles of one row; at large text in a phone's column each
            // takes the row, so neither reading is cut.
            if (scale >= 1.5 && width < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.small,
                children: [open, logged],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SketchSpacing.small,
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

  /// A row of the plan, with the width of its grip.
  Widget _planRow(Task task, double grip) {
    final tracking = c.data.timer?.taskId == task.id;
    final project = c.projectName(task.project);
    final title = w.text(task.title);
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: grip),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: SketchListTile(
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
            onTap: () => c.changeTasks([task.id], done: !task.done),
            showChevron: false,
            // A row's own padding, past the grip.
            style: SketchStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  SketchSpacing.regular + grip,
                  SketchSpacing.small + 2,
                  SketchSpacing.regular,
                  SketchSpacing.small + 2,
                ),
              ),
            ),
            leading: ExcludeSemantics(
              child: _Lead(
                key: ValueKey('today-plan-lead-${task.id}'),
                child: _CheckMark(value: task.done),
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

  Widget _block(TimeEntry entry, int index, bool rule) => SketchListTile(
    leading: _Lead(
      key: ValueKey('today-blocks-lead-$index'),
      child: _ProjectMark(project: entry.project),
    ),
    title: Text(w.text(entry.note)),
    subtitle: Text(
      '${w.timeRange(entry)}$_metaSep${c.projectName(entry.project)}',
    ),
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

/// A project's mark: a small pencilled square in one of three inks, the
/// open studio in the accent, the field guide in the success ink, the
/// workshops in the warning ink.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final colors = SketchTheme.of(context).colors;
    final index = projects.indexWhere((p) => p.id == project);
    final ink = switch (index % 3) {
      0 => colors.accent,
      1 => colors.success,
      _ => colors.warning,
    };
    return SizedBox.square(
      dimension: 14,
      child: SketchFrame(
        seed: 0x5e7 + index,
        decoration: SketchDecoration(
          fill: ink,
          edge: colors.pencil,
          stroke: 1.2,
        ),
      ),
    );
  }
}

/// A status lamp: a pencilled square, the sunk paper while off, filled in
/// the accent while its timer runs.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit, required this.size});
  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = SketchTheme.of(context).colors;
    return SizedBox.square(
      dimension: size,
      child: SketchFrame(
        seed: 0x1a3,
        decoration: SketchDecoration(
          fill: lit ? colors.accent : colors.sunk,
          edge: colors.pencil,
          stroke: 1.2,
        ),
      ),
    );
  }
}

/// A reading on a card: its measure over its figure; a tap opens where the
/// figure comes from.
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
    final theme = SketchTheme.of(context);
    final type = theme.textTheme;
    return SketchCard(
      onTap: onTap,
      semanticLabel: '$label, $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SketchSpacing.tight,
        children: [
          Row(
            spacing: SketchSpacing.small,
            children: [
              Icon(icon, size: 16, color: theme.colors.textMuted),
              Flexible(
                child: Text(
                  label,
                  style: type.labelSmall.copyWith(
                    color: theme.colors.textMuted,
                  ),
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

/// A Today section: its heading over its rows in one pencilled group, so a
/// pair can stand its two groups at one height.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.header,
    required this.index,
    required this.rows,
  });
  final String header, index;
  final List<_Row> rows;

  Widget heading() => SketchSectionHeader(Text(header));

  /// The frame alone, keyed as the section when [keyed], for a pair under
  /// its own headings; in a pair's row it takes the row's height.
  Widget frame({bool keyed = true}) => SketchListGroup(
    key: keyed ? key : null,
    children: [for (final (i, row) in rows.indexed) row(i < rows.length - 1)],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [heading(), frame(keyed: false)],
  );
}

/// The week's hours on a card: each day a slot, its hours a block risen in
/// it in the warning ink, today's in the accent.
class _WeekHours extends StatelessWidget {
  const _WeekHours({
    required this.words,
    required this.daily,
    required this.narrow,
  });
  final StintWords words;
  final List<int> daily;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final colors = theme.colors, week = mondayOf(studyToday);
    final maximum = daily.fold(480, (a, b) => a > b ? a : b);
    final scale = ((maximum + 479) ~/ 480) * 480;
    return SketchCard(
      key: const ValueKey('today-chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SketchSpacing.tight,
        children: [
          Text(
            words.duration(scale),
            style: theme.textTheme.figure.copyWith(color: colors.textMuted),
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
                        spacing: SketchSpacing.small,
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
                            style: theme.textTheme.bodySmall.copyWith(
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
    final colors = SketchTheme.of(context).colors;
    // The hours read as data on the well's floor (3:1, a chart's marks):
    // each ink keeps its hue at a tone that reads.
    final ink = RawPalette.readableTone(
      today ? colors.accent : colors.warning,
      on: [colors.sunk],
      ratio: 3,
    );
    return Center(
      child: SizedBox(
        width: _width,
        child: LayoutBuilder(
          builder: (_, box) => DecoratedBox(
            decoration: BoxDecoration(
              color: colors.sunk,
              border: Border.all(color: colors.hairline),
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
                      child: ColoredBox(color: ink),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
