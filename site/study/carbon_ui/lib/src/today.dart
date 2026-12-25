part of '../stint_carbon.dart';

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

  Widget today() => CarbonScreen(
    topBar: CarbonAppBar(
      title: Text(w.today),
      actions: [
        glyphKey(CarbonIcons.help, w.takeTour, takeTour),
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
          // The plan in Maya's order: drag a row by its grip (or a long press
          // anywhere on it) to move it; the list of every task closes the
          // frame.
          final planFrame = CarbonListGroup(
            key: const ValueKey('today-plan-face'),
            children: [
              // Tab walks the whole list, grips and rows, before the row
              // under it.
              FocusTraversalGroup(
                key: const ValueKey('today-plan'),
                child: tasks.isEmpty
                    ? _plain(w.noTasksToday, false)
                    : StintGripList(
                        builder: (row) => CarbonReorderableList<Task>(
                          items: tasks,
                          labelOf: (task) => w.text(task.title),
                          onReorder: c.movePlan,
                          itemBuilder: (_, task) =>
                              row((grip) => _planRow(task, grip)),
                        ),
                      ),
              ),
              CarbonListTile(
                leading: const _Lead(
                  key: ValueKey('today-plan-lead-all'),
                  child: Icon(CarbonIcons.listChecked),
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
          final planHeading = CarbonSectionHeader(Text(w.todaysPlan));
          final plan = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [planHeading, planFrame],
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
              (rule) => CarbonListTile(
                leading: const _Lead(child: Icon(CarbonIcons.time)),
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
                (rule) => CarbonListTile(
                  leading: _Lead(
                    key: ValueKey('today-later-lead-${t.id}'),
                    child: const Icon(CarbonIcons.calendar),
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
                (rule) => CarbonListTile(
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
            builder: (_, time) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CarbonSectionHeader(Text(w.recentActivity)),
                CarbonListGroup(
                  children: [
                    if (c.data.activity.isEmpty)
                      _plain(w.noActivity, false)
                    else
                      Padding(
                        padding: const EdgeInsets.all(CarbonSpacing.spacing05),
                        child: CarbonTimeline(
                          key: const ValueKey('today-feed'),
                          entries: [
                            for (final event in c.data.activity)
                              CarbonTimelineEntry(
                                title: w.eventAction(
                                  event,
                                  c.personName(event.person),
                                ),
                                time: w
                                    .timeAgo(event.at, time.data!)
                                    .replaceAll(' ', ' '),
                                body: w.text(event.subject),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
          Widget sections(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CarbonSpacing.spacing06,
            children: items,
          );
          final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
          final week = KeyedSubtree(key: weekSpot, child: _weekCard());
          return sections([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CarbonSpacing.spacing02,
              children: [
                Text(
                  '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
                  style: theme.textTheme.label01.copyWith(
                    color: theme.colors.textSecondary,
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(w.greeting, style: theme.textTheme.heading05),
                ),
              ],
            ),
            if (wide) ...[
              Table(
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                columnWidths: const {
                  1: FixedColumnWidth(CarbonSpacing.spacing06),
                },
                children: [
                  TableRow(children: [timer, const SizedBox.shrink(), week]),
                ],
              ),
              _paired(
                (planHeading, planFrame),
                (people.heading(), people.frame()),
                together: tasks.isNotEmpty,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CarbonSpacing.spacing06,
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

  Widget _plain(String text, bool rule) => CarbonListTile(title: Text(text));

  /// Two sections side by side: their headings on one line, their frames at
  /// one height when [together]. A day with nothing due keeps its plan to its
  /// own rows rather than a frame as tall as the team's.
  Widget _paired(
    (Widget, Widget) first,
    (Widget, Widget) second, {
    bool together = true,
  }) {
    // The frames lay out before they level: the plan's reorderable list is
    // a scroll view, which can't say how tall it would be.
    final frames = together
        ? StintColumns(
            minWidth: 0,
            spacing: CarbonSpacing.spacing06,
            children: [
              FocusTraversalGroup(key: planSpot, child: first.$2),
              second.$2,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CarbonSpacing.spacing06,
            children: [
              Expanded(
                child: FocusTraversalGroup(key: planSpot, child: first.$2),
              ),
              Expanded(child: second.$2),
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CarbonSpacing.spacing06,
          children: [
            Expanded(child: first.$1),
            Expanded(child: second.$1),
          ],
        ),
        frames,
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
      final id = await showCarbonDialog<String>(
        context: context,
        builder: (dialog) => CarbonDialog(
          title: Text(title),
          actions: [
            CarbonButton.text(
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
              child: CarbonCommandPalette(
                autofocus: true,
                hintText: w.search,
                commands: [
                  for (final item in choices)
                    CarbonCommand(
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
              style: type.heading06.copyWith(
                color: active ? colors.textPrimary : colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    // The timer is the page's first tile: a status dot in support-success
    // while it runs, the task in heading-03, the clock in heading-06's light
    // figures.
    final readout = CarbonCard(
      key: const ValueKey('today-timer-well'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: CarbonSpacing.spacing03,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CarbonSpacing.spacing02,
            children: [
              // The timer's state as Carbon writes a status: a tag, green
              // while it runs, gray while it is stopped.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CarbonTag(
                  key: const ValueKey('today-timer-label'),
                  label: Text(active ? w.runningTimer : w.stoppedTimer),
                  type: active ? CarbonTagType.green : CarbonTagType.gray,
                ),
              ),
              Text(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.heading03.copyWith(
                  color: active ? colors.textPrimary : colors.textSecondary,
                ),
              ),
              if (active)
                Text(
                  '${c.projectName(task.project)}$_metaSep${w.since(timer.start)}',
                  style: type.bodyCompact01.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              else if (latest != null &&
                  latest.kind == ActivityKind.logged &&
                  latest.person == 'maya')
                Text(
                  w.eventAction(latest, c.personName(latest.person)),
                  style: type.bodyCompact01.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              else if (choices.isEmpty)
                Text(
                  w.noTimerTasks,
                  style: type.bodyCompact01.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              if (active)
                StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(minutes: 1)),
                  initialData: c.repository.now(),
                  builder: (_, time) => switch (c.estimateAt(time.data!)) {
                    final spent? => Padding(
                      padding: const EdgeInsets.only(
                        top: CarbonSpacing.spacing03,
                      ),
                      child: CarbonProgressBar(
                        value: spent.spent / spent.estimate,
                        helperText: w.spentOfEstimate(
                          spent.spent,
                          spent.estimate,
                        ),
                        semanticLabel: w.againstEstimate,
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
        final stop = CarbonButton.primary(
          key: const ValueKey('today-action-first'),
          icon: const Icon(CarbonIcons.checkbox),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = CarbonButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(CarbonIcons.arrowsHorizontal),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(
                first: stop,
                second: change,
                spacing: CarbonSpacing.spacing03,
                runSpacing: CarbonSpacing.spacing03,
              )
            : CarbonButton.primary(
                icon: const Icon(CarbonIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing04,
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
          icon: CarbonIcons.listChecked,
          label: w.openTasks,
          value: count,
          onTap: () => go(Place.tasks),
        );
        final logged = _Stat(
          key: const ValueKey('today-stat-hours'),
          icon: CarbonIcons.time,
          label: w.hoursThisWeek,
          value: hours,
          onTap: () => go(Place.time),
        );
        final chart = _WeekHours(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing04,
          children: [
            // Two tiles of one row; at large text in a phone's column each
            // takes the row, so neither reading is cut.
            if (scale >= 1.5 && width < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing03,
                children: [open, logged],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CarbonSpacing.spacing03,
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
          child: CarbonListTile(
            title: Text(title),
            subtitle: Text(project),
            onTap: () => c.changeTasks([task.id], done: !task.done),
            showChevron: false,
            // A row's own padding, past the grip.
            style: CarbonStyle(
              // The tile's own fills, clear, so the grip shows through them.
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? _clear(
                        theme.colors.layerActive01,
                        theme.colors.background,
                      )
                    : states.contains(WidgetState.hovered)
                    ? _clear(theme.colors.layerHover01, theme.colors.background)
                    : null,
              ),
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  CarbonSpacing.spacing05 + grip,
                  14,
                  CarbonSpacing.spacing05,
                  14,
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

  Widget _block(TimeEntry entry, int index, bool rule) => CarbonListTile(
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

/// A project's mark: a 12 px square in its colour from Carbon's
/// categorical palette, as a chart's legend marks a series.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final colors = CarbonTheme.of(context).colors;
    final index = projects.indexWhere((p) => p.id == project);
    return SizedBox.square(
      dimension: 12,
      child: ColoredBox(
        color: carbonSeriesColor(colors, index < 0 ? 0 : index),
      ),
    );
  }
}

/// A status dot, Carbon's status indicator: support-success while its timer
/// runs, a ring in border-strong while it is stopped.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit, required this.size});
  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = CarbonTheme.of(context).colors;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: CircleBorder(
            side: lit
                ? BorderSide.none
                : BorderSide(color: colors.borderStrong01, width: 1.5),
          ),
          color: lit ? colors.supportSuccess : null,
        ),
      ),
    );
  }
}

/// Carbon's checkbox face alone, for a row that is pressed whole: 16 square,
/// a 1 px icon-primary line, filled icon-primary with an icon-inverse tick
/// when checked.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) {
    final colors = CarbonTheme.of(context).colors;
    return SizedBox.square(
      dimension: 16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: value ? colors.iconPrimary : null,
          border: value ? null : Border.all(color: colors.iconPrimary),
          borderRadius: const BorderRadius.all(Radius.circular(2)),
        ),
        child: value
            ? CarbonChoiceTick(value: true, color: colors.iconInverse)
            : null,
      ),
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
    final theme = CarbonTheme.of(context);
    final type = theme.textTheme;
    return CarbonCard(
      onTap: onTap,
      semanticLabel: '$label, $value',
      // The key's name says its measure and figure; the words under it are
      // not said again.
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CarbonSpacing.spacing02,
          children: [
            Row(
              spacing: CarbonSpacing.spacing03,
              children: [
                Icon(icon, size: 16, color: theme.colors.textSecondary),
                Flexible(
                  child: Text(
                    label,
                    style: type.label01.copyWith(
                      color: theme.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            // The timer is the figure Today leads with; a stat reads a step
            // under it, so a narrow column keeps its value on one line.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                softWrap: false,
                style: type.heading04.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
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
  });
  final String header, index;
  final List<_Row> rows;

  Widget heading() => CarbonSectionHeader(Text(header));

  /// The frame alone, keyed as the section when [keyed], for a pair under
  /// its own headings; in a pair's row it takes the row's height.
  Widget frame({bool keyed = true}) => CarbonListGroup(
    key: keyed ? key : null,
    children: [for (final (i, row) in rows.indexed) row(i < rows.length - 1)],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [heading(), frame(keyed: false)],
  );
}

/// The week's hours on a card: each day a slot, its hours a block
/// risen in it in the brass, today's in the carbon.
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
    final theme = CarbonTheme.of(context);
    final colors = theme.colors, week = mondayOf(studyToday);
    final maximum = daily.fold(480, (a, b) => a > b ? a : b);
    final scale = ((maximum + 479) ~/ 480) * 480;
    return CarbonCard(
      key: const ValueKey('today-chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CarbonSpacing.spacing02,
        children: [
          // The scale's top, as a Carbon chart labels its axis.
          Text(
            words.duration(scale),
            style: theme.textTheme.label01.copyWith(
              color: colors.textSecondary,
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
                        spacing: CarbonSpacing.spacing03,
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
                            style: theme.textTheme.label01.copyWith(
                              letterSpacing: 0,
                              color: addDays(week, i) == studyToday
                                  ? colors.textPrimary
                                  : colors.textSecondary,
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

/// One day's column of a Carbon simple bar chart: the day's hours a bar in
/// the categorical palette's first colour, standing on the axis line.
/// A day with no hours shows the axis alone.
class _DaySlot extends StatelessWidget {
  const _DaySlot({super.key, required this.share, required this.today});
  final double share;
  final bool today;

  static const double _width = 16;

  @override
  Widget build(BuildContext context) {
    final colors = CarbonTheme.of(context).colors;
    return LayoutBuilder(
      builder: (_, box) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (share > 0)
            SizedBox(
              width: _width,
              height: (box.maxHeight * share).clamp(2, box.maxHeight - 1),
              // Carbon's first categorical colour, toned where it would read
              // under 3:1 on the card (Gray 90's layer-01).
              child: ColoredBox(
                color: RawPalette.readableTone(
                  carbonSeriesColor(colors, 0),
                  on: [colors.layer01],
                  ratio: 3,
                ),
              ),
            ),
          SizedBox(
            width: _width + 8,
            height: 1,
            child: ColoredBox(
              color: today ? colors.borderInverse : colors.borderStrong01,
            ),
          ),
        ],
      ),
    );
  }
}

/// The clearest colour that shows as [fill] over [ground].
Color _clear(Color fill, Color ground) {
  double least(double f, double g) => f == g
      ? 0
      : f < g
      ? (g - f) / g
      : (f - g) / (1 - g);
  final a = max(
    least(fill.r, ground.r),
    max(least(fill.g, ground.g), least(fill.b, ground.b)),
  );
  if (a == 0) return ground.withValues(alpha: 0);
  double part(double f, double g) => ((f - g * (1 - a)) / a).clamp(0.0, 1.0);
  return Color.from(
    alpha: a,
    red: part(fill.r, ground.r),
    green: part(fill.g, ground.g),
    blue: part(fill.b, ground.b),
  );
}
