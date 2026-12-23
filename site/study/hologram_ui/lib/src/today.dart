part of '../stint_hologram.dart';

/// A row of a section.
typedef _Row = Widget Function();

extension _Today on _WorkspaceState {
  /// The separator inside a meta line: a middle dot, or in Arabic the Arabic
  /// comma, because a middle dot beside Arabic-Indic figures reads as a zero.
  String get _sep => w.arabic ? '، ' : ' · ';

  /// The separator inside a list or timer meta line. At 200% text such a
  /// line wraps anyway, so its two parts take a line each rather than one
  /// breaking at the separator.
  String get _metaSep =>
      MediaQuery.textScalerOf(context).scale(1) >= 1.5 ? '\n' : _sep;

  Widget today() => _Screen(
    topBar: HologramAppBar(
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
            rows: [
              () => FocusTraversalGroup(
                key: const ValueKey('today-plan'),
                child: tasks.isEmpty
                    ? _plain(w.noTasksToday)
                    : StintGripList(
                        builder: (row) => HologramReorderableList<Task>(
                          items: tasks,
                          shrinkWrap: true,
                          labelOf: (task) => w.text(task.title),
                          onReorder: c.movePlan,
                          itemBuilder: (_, task) =>
                              row((beside) => _planRow(task, beside)),
                        ),
                      ),
              ),
              () => HologramListRow(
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
            rows: [
              if (entries.isEmpty) () => _plain(w.noBlocks),
              for (final (i, entry) in entries.indexed) () => _block(entry, i),
              () => HologramListRow(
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
            rows: [
              if (upcoming.isEmpty) () => _plain(w.allClear),
              for (final t in upcoming)
                () => HologramListRow(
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
            rows: [
              for (final p in team)
                () => HologramListRow(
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
          final large = largeText(ctx);
          final feed = StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (_, time) => _Section(
              header: w.recentActivity,
              rows: [
                if (c.data.activity.isEmpty)
                  () => _plain(w.noActivity)
                else
                  () => Padding(
                    padding: const EdgeInsets.all(16),
                    child: HologramTimeline(
                      key: const ValueKey('today-feed'),
                      entries: [
                        for (final event in c.data.activity)
                          HologramTimelineEntry(
                            title: w.eventAction(
                              event,
                              c.personName(event.person),
                            ),
                            // The time stands at the title's end, or under the
                            // subject where large text leaves it no room there.
                            time: large
                                ? null
                                : w.timeAgo(event.at, time.data!),
                            subtitle: large
                                ? '${w.text(event.subject)}\n${w.timeAgo(event.at, time.data!)}'
                                : w.text(event.subject),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
          Widget sections(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _section,
            children: items,
          );
          final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
          final week = KeyedSubtree(key: weekSpot, child: _weekCard());
          return sections([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
                  style: theme.textTheme.label.copyWith(
                    color: theme.colors.inkMuted,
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
                columnWidths: const {1: FixedColumnWidth(_section)},
                children: [
                  TableRow(children: [timer, const SizedBox.shrink(), week]),
                ],
              ),
              _paired(plan, people, together: tasks.isNotEmpty),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _section,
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

  Widget _plain(String text) => HologramListRow(title: Text(text));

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
      columnWidths: const {1: FixedColumnWidth(_section)},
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
            spacing: _section,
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
      final id = await showHologramDialog<String>(
        context: context,
        builder: (dialog) => HologramDialog(
          title: Text(title),
          actions: [
            HologramButton.text(
              onPressed: () => Navigator.pop(dialog),
              child: Text(w.cancel),
            ),
          ],
          content: Semantics(
            label: title,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    52 * scale.clamp(1, 1.6) * (scale > 1.4 ? 3 : 5) + 56,
              ),
              child: HologramCommandPalette(
                autofocus: true,
                hintText: w.search,
                emptyText: w.noMatches,
                commands: [
                  for (final item in choices)
                    HologramCommand(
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
                color: active ? colors.ink : colors.inkMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    // The timer is the page's one projection: a lamp lit while it runs, the
    // task, the clock in large figures.
    final readout = HologramCard(
      key: const ValueKey('today-timer-well'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  // The words' ink, capitals down to descenders, centres about
                  // a quarter of their size over their baseline in Latin and
                  // a third in Arabic: the lamp stands between, on the first
                  // line when the words wrap.
                  _Lifted(
                    lift:
                        MediaQuery.textScalerOf(context)
                            .scale(type.label.fontSize!) *
                        0.3,
                    child: _Lamp(
                      key: const ValueKey('today-timer-lamp'),
                      lit: active,
                      size: 10 * scale.clamp(1, 1.35),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      active ? w.runningTimer : w.stoppedTimer,
                      key: const ValueKey('today-timer-label'),
                      style: type.label.copyWith(
                        color: active ? colors.ink : colors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.heading.copyWith(
                  color: active ? colors.ink : colors.inkMuted,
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
                          HologramProgress(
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
        // Stop is the dense key, the one main action while the clock runs;
        // Switch task is a key beside it.
        final stop = HologramButton.primary(
          key: const ValueKey('today-action-first'),
          icon: const Icon(LucideIcons.square),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = HologramButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(LucideIcons.arrowLeftRight),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(first: stop, second: change, spacing: 8, runSpacing: 8)
            : HologramButton.primary(
                icon: const Icon(LucideIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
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
        // Each reading a tile: its measure over its figure. Pressed, it
        // opens the place the figure comes from.
        // In a narrow column the figures take a step down, so the hours keep
        // to one line.
        final figure = width < 360 ? theme.textTheme.headline : null;
        final open = _Stat(
          key: const ValueKey('today-stat-tasks'),
          label: w.openTasks,
          value: count,
          figure: figure,
          onTap: () => go(Place.tasks),
        );
        final logged = _Stat(
          key: const ValueKey('today-stat-hours'),
          label: w.hoursThisWeek,
          value: hours,
          figure: figure,
          onTap: () => go(Place.time),
        );
        final chart = _WeekBars(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            // Two tiles of one row; at large text in a phone's column each
            // takes the row, so neither reading is cut.
            if (scale >= 1.5 && width < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [open, logged],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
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
    const start = 14.0, v = 10.0;
    final grip = beside - start;
    return StintRow(
      reach: EdgeInsetsDirectional.fromSTEB(start, v, grip, v),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: HologramListRow(
            title: Text(
              title,
              style: task.done
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: theme.colors.inkMuted,
                    )
                  : null,
            ),
            subtitle: Text(project),
            onTap: () => c.changeTasks([task.id], done: !task.done),
            // A row's own padding, clear of the grip.
            padding: EdgeInsetsDirectional.fromSTEB(
              12 + start,
              8 + v,
              12 + grip,
              8 + v,
            ),
            leading: ExcludeSemantics(
              child: _Lead(
                key: ValueKey('today-plan-lead-${task.id}'),
                child: HologramCheckIndicator(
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

  Widget _block(TimeEntry entry, int index) => HologramListRow(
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

/// A project's mark: a small shape of light, one shape a project, so the
/// marks tell the projects apart in one hue: the open studio a disc, the
/// field guide a square, the workshops a diamond. Each is a solid shape in
/// the light's colour, a bullet: an outlined shape this small reads as a
/// checkbox or a radio beside a plan.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final colors = HologramTheme.of(context).colors;
    final shape = projects.indexWhere((p) => p.id == project) % 3;
    final mark = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.light,
        borderRadius: BorderRadius.circular(shape == 0 ? 999 : 1.5),
      ),
      child: SizedBox.square(dimension: shape == 2 ? 7 : 8),
    );
    return SizedBox.square(
      dimension: 14,
      child: Center(
        child: shape == 2
            ? Transform.rotate(angle: 0.785398, child: mark)
            : mark,
      ),
    );
  }
}

/// Stands its child's centre [lift] over the baseline of the words beside it
/// in a baseline row.
class _Lifted extends SingleChildRenderObjectWidget {
  const _Lifted({required this.lift, super.child});
  final double lift;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLifted(lift);

  @override
  void updateRenderObject(BuildContext context, _RenderLifted renderObject) =>
      renderObject.lift = lift;
}

class _RenderLifted extends RenderProxyBox {
  _RenderLifted(this._lift);

  double get lift => _lift;
  double _lift;
  set lift(double value) {
    if (value == _lift) return;
    _lift = value;
    markNeedsLayout();
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      size.height / 2 + _lift;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => getDryLayout(constraints).height / 2 + _lift;
}

/// A status lamp: a dark well while off, a disc of the success light while
/// its timer runs.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit, required this.size});
  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final kind = lit
        ? HologramSurfaceKind.indicator
        : HologramSurfaceKind.track;
    final states = lit ? const {WidgetState.selected} : const <WidgetState>{};
    // A lamp is its own light: no emitter under it and no bloom leaning up
    // from it, so it stands on its label's centre line.
    return HologramSurface(
      kind: kind,
      tone: lit ? HologramTone.success : null,
      states: states,
      radius: 999,
      light: HologramLight.of(
        kind,
        states,
        colors: theme.colors,
        effects: theme.effects,
        tone: lit ? HologramTone.success : null,
      ).copyWith(bloom: 0, base: 0),
      child: SizedBox.square(dimension: size),
    );
  }
}

/// A reading: its measure over its figure; a tap opens where the figure
/// comes from.
class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.figure,
  });
  final String label, value;
  final VoidCallback onTap;

  /// The figure's text style, in place of the theme's.
  final TextStyle? figure;

  @override
  Widget build(BuildContext context) => HologramStat(
    label: label,
    value: value,
    onPressed: onTap,
    style: figure == null
        ? null
        : RawStyle(textStyle: WidgetStatePropertyAll(figure)),
  );
}

/// A Today section: its heading over its rows on one plane, so a pair can
/// stand its two planes at one height.
class _Section extends StatelessWidget {
  const _Section({super.key, required this.header, required this.rows});
  final String header;
  final List<_Row> rows;

  Widget heading() => HologramSectionHeader(Text(header), ruled: false);

  /// The plane alone, keyed as the section when [keyed], for a pair under
  /// its own headings; in a pair's row it takes the row's height.
  Widget frame({bool keyed = true}) => Builder(
    key: keyed ? key : null,
    builder: (context) => HologramSurface(
      kind: HologramSurfaceKind.plane,
      radius: HologramTheme.of(context).panelRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                const HologramDivider(space: 1, indent: 12, endIndent: 12),
              row(),
            ],
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [heading(), frame(keyed: false)],
  );
}

/// The week's hours on a card: each day a dark slot, its hours a column of
/// light risen in it from the emitter, today's the densest.
class _WeekBars extends StatelessWidget {
  const _WeekBars({
    required this.words,
    required this.daily,
    required this.narrow,
  });
  final StintWords words;
  final List<int> daily;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final colors = theme.colors, week = mondayOf(studyToday);
    // The week's own scale: whole steps over its longest day, not a fixed
    // working day a light week sits low under.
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
    return HologramCard(
      key: const ValueKey('today-chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(
            words.duration(scale),
            style: theme.textTheme.caption.copyWith(
              color: colors.inkMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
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
                        spacing: 8,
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
                              color: addDays(week, i) == studyToday
                                  ? colors.ink
                                  : colors.inkMuted,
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

/// One day's slot: a narrow dark track, its hours a column of light risen
/// in it from the foot. A day with no hours leaves the track empty.
class _DaySlot extends StatelessWidget {
  const _DaySlot({super.key, required this.share, required this.today});
  final double share;
  final bool today;

  static const double _width = 14;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: _width,
      child: LayoutBuilder(
        builder: (_, box) => HologramSurface(
          kind: HologramSurfaceKind.track,
          radius: _width / 2,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: share <= 0
                ? const SizedBox(width: _width)
                : HologramSurface(
                    kind: HologramSurfaceKind.indicator,
                    states: today ? const {WidgetState.selected} : const {},
                    radius: _width / 2,
                    child: SizedBox(
                      width: _width,
                      height: (box.maxHeight * share).clamp(
                        _width,
                        box.maxHeight,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
