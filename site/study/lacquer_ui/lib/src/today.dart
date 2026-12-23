part of '../stint_lacquer.dart';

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

  Widget today() => LacquerScreen(
    topBar: LacquerAppBar(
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
            // The list stands on its own surface, over the section's.
            lead: tasks.isEmpty
                ? null
                : FocusTraversalGroup(
                    key: const ValueKey('today-plan'),
                    child: StintGripList(
                      builder: (row) => LacquerReorderableList<Task>(
                        items: tasks,
                        labelOf: (task) => w.text(task.title),
                        onReorder: c.movePlan,
                        itemBuilder: (_, task) =>
                            row((beside) => _planRow(task, beside)),
                      ),
                    ),
                  ),
            key: const ValueKey('today-plan-face'),
            header: w.todaysPlan,
            index: index(1),
            rows: [
              if (tasks.isEmpty)
                (rule) => KeyedSubtree(
                  key: const ValueKey('today-plan'),
                  child: _plain(w.noTasksToday, rule),
                ),
              (rule) => LacquerListTile(
                leading: const _Lead(
                  key: ValueKey('today-plan-lead-all'),
                  child: Icon(LucideIcons.listChecks),
                ),
                title: Text(w.viewTasks),
                subtitle: stintText(
                  tasks.isEmpty
                      ? null
                      : w.progress(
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
              (rule) => LacquerListTile(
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
                (rule) => LacquerListTile(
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
                (rule) => LacquerListTile(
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
                    padding: const EdgeInsets.all(LacquerSpacing.medium),
                    child: LacquerTimeline(
                      key: const ValueKey('today-feed'),
                      entries: [
                        for (final event in c.data.activity)
                          LacquerTimelineEntry(
                            title: Text(
                              w.eventAction(event, c.personName(event.person)),
                            ),
                            time: Text(w.timeAgo(event.at, time.data!)),
                            body: Text(w.text(event.subject)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
          Widget sections(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LacquerSpacing.large,
            children: items,
          );
          final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
          final week = KeyedSubtree(key: weekSpot, child: _weekCard());
          return sections([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LacquerSpacing.tight,
              children: [
                Text(
                  '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}'
                      .toUpperCase(),
                  style: theme.textTheme.label.copyWith(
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
                columnWidths: const {1: FixedColumnWidth(LacquerSpacing.large)},
                children: [
                  TableRow(children: [timer, const SizedBox.shrink(), week]),
                ],
              ),
              _paired(plan, people, together: tasks.isNotEmpty),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LacquerSpacing.large,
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

  Widget _plain(String text, bool rule) => LacquerListTile(title: Text(text));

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
      columnWidths: const {1: FixedColumnWidth(LacquerSpacing.large)},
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
            spacing: LacquerSpacing.large,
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
      final id = await showLacquerDialog<String>(
        context: context,
        builder: (dialog) => LacquerDialog(
          title: Text(title),
          actions: [
            LacquerButton.text(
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
              child: LacquerCommandPalette(
                autofocus: true,
                hintText: w.search,
                commands: [
                  for (final item in choices)
                    LacquerCommand(
                      label: Text(w.text(item.title)),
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

    // The timer is the page's hero card: a lamp in the lacquer while
    // it runs, the task in the heading face, the clock in big figures.
    final readout = LacquerCard(
      key: const ValueKey('today-timer-well'),
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: LacquerSpacing.small,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LacquerSpacing.tight,
            children: [
              Row(
                spacing: LacquerSpacing.small,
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
                      style: type.label.copyWith(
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
                          LacquerProgressBar(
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
        // Stop is the primary key, the one main action while the clock runs;
        // Switch task is an outlined key beside it.
        final stop = LacquerButton.primary(
          key: const ValueKey('today-action-first'),
          icon: const Icon(LucideIcons.square),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = LacquerButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(LucideIcons.arrowLeftRight),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(
                first: stop,
                second: change,
                spacing: LacquerSpacing.small,
                runSpacing: LacquerSpacing.small,
              )
            : LacquerButton.primary(
                icon: const Icon(LucideIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LacquerSpacing.medium,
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
        // Each reading is a card: its measure in capitals over its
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
        final chart = _WeekHours(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LacquerSpacing.medium,
          children: [
            // Two tiles of one row; at large text in a phone's column each
            // takes the row, so neither reading is cut.
            if (scale >= 1.5 && width < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.small,
                children: [open, logged],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: LacquerSpacing.small,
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
    // The list keeps the grip before the row and an inset after it.
    const end = LacquerSpacing.regular;
    final grip = beside - end;
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: grip, end: end),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: LacquerListTile(
            title: Text(title),
            subtitle: Text(project),
            onTap: () => c.changeTasks([task.id], done: !task.done),
            // A row's own padding, past the grip.
            style: LacquerStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  14 + grip,
                  LacquerSpacing.medium,
                  14 + end,
                  LacquerSpacing.medium,
                ),
              ),
            ),
            leading: ExcludeSemantics(
              child: _Lead(
                key: ValueKey('today-plan-lead-${task.id}'),
                child: LacquerCheckIndicator(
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

  Widget _block(TimeEntry entry, int index, bool rule) => LacquerListTile(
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

/// A project's mark: a small lozenge in one of three inks, the open studio
/// in the lacquer, the field guide in the brass, the workshops in the info
/// ink.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final colors = LacquerTheme.of(context).colors;
    final ink = switch (projects.indexWhere((p) => p.id == project) % 3) {
      0 => colors.lacquer,
      1 => colors.metal,
      _ => colors.info,
    };
    return SizedBox.square(
      dimension: 14,
      child: Center(child: LacquerLozenge(size: 12, color: ink)),
    );
  }
}

/// A status lamp: a lozenge, the strong hairline's ink while off, the
/// lacquer while its timer runs.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit, required this.size});
  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = LacquerTheme.of(context).colors;
    return LacquerLozenge(
      size: size,
      color: lit ? colors.lacquer : colors.lineStrong,
    );
  }
}

/// A reading on a card: its measure in capitals over its figure; a tap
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
    final theme = LacquerTheme.of(context);
    final type = theme.textTheme;
    // Beside the timer's frame the tiles take one string: one showpiece
    // frame to a screen.
    return LacquerCard(
      ornament: LacquerCardOrnament.single,
      onTap: onTap,
      semanticLabel: '$label, $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LacquerSpacing.tight,
        children: [
          Row(
            spacing: LacquerSpacing.small,
            children: [
              Icon(icon, size: 16, color: theme.colors.textMuted),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: type.label.copyWith(color: theme.colors.textMuted),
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

/// A Today section: its heading over its rows in one list group,
/// so a pair can stand its two frames at one height.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.header,
    required this.index,
    required this.rows,
    this.lead,
  });
  final String header, index;
  final List<_Row> rows;

  /// A part with its own card, set over the section's: the plan's
  /// reorderable list over the row to every task.
  final Widget? lead;

  Widget heading() => LacquerSectionHeader(Text(header));

  /// The frame alone, keyed as the section when [keyed], for a pair under
  /// its own headings; in a pair's row it takes the row's height.
  Widget frame({bool keyed = true}) {
    final group = LacquerListGroup(
      key: keyed ? key : null,
      children: [for (final (i, row) in rows.indexed) row(i < rows.length - 1)],
    );
    if (lead == null) return group;
    // Set beside a taller section, the group keeps to the foot.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: LacquerSpacing.medium,
      children: [lead!, group],
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [heading(), frame(keyed: false)],
  );
}

/// The week's hours on a card: each day a slot, its hours a block
/// risen in it in the brass, today's in the lacquer.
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
    final theme = LacquerTheme.of(context);
    final colors = theme.colors, week = mondayOf(studyToday);
    final maximum = daily.fold(480, (a, b) => a > b ? a : b);
    final scale = ((maximum + 479) ~/ 480) * 480;
    return LacquerCard(
      key: const ValueKey('today-chart'),
      ornament: LacquerCardOrnament.single,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.tight,
        children: [
          Text(
            words.duration(scale),
            style: theme.textTheme.label.copyWith(
              letterSpacing: 0,
              color: colors.textMuted,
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
                        spacing: LacquerSpacing.small,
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
                            style: theme.textTheme.label.copyWith(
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
    final colors = LacquerTheme.of(context).colors;
    // The hours read as data on the well's floor (3:1, a chart's marks):
    // each ink keeps its hue at a tone that reads.
    final ink = RawPalette.readableTone(
      today ? colors.lacquer : colors.metal,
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
              border: Border.all(color: colors.line),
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
