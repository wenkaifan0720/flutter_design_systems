part of '../stint_clay.dart';

extension _Today on _WorkspaceState {
  /// The separator inside a meta line: a middle dot, or in Arabic the Arabic
  /// comma, because a middle dot beside Arabic-Indic figures reads as a zero.
  String get _sep => w.arabic ? '، ' : ' · ';

  /// The separator inside a list or timer meta line. At 200% text such a
  /// line wraps anyway, so its two parts take a line each rather than one
  /// breaking at the separator.
  String get _metaSep =>
      MediaQuery.textScalerOf(context).scale(1) >= 1.5 ? '\n' : _sep;

  Widget today() => ClayScreen(
    topBar: ClayTopBar(
      title: Text(w.today),
      actions: [
        ClayIconButton(
          tooltip: w.takeTour,
          icon: const Icon(LucideIcons.circleQuestionMark),
          onPressed: takeTour,
        ),
        KeyedSubtree(key: commandSpot, child: command),
      ],
    ),
    fullBleed: _desk,
    body: _underBar(
      dataBody(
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
                        builder: (row) => ClayReorderableList<Task>(
                          items: tasks,
                          // The rows draw the grips.
                          style: const ClayStyle(
                            iconSize: WidgetStatePropertyAll(0),
                          ),
                          labelOf: (task) => w.text(task.title),
                          onReorder: c.movePlan,
                          itemBuilder: (_, task) =>
                              row((beside) => _planRow(task, beside)),
                        ),
                      ),
                    ),
              key: const ValueKey('today-plan-face'),
              header: w.todaysPlan,
              rows: [
                if (tasks.isEmpty)
                  KeyedSubtree(
                    key: const ValueKey('today-plan'),
                    child: ClayListTile(title: Text(w.noTasksToday)),
                  ),
                ClayListTile(
                  leading: const Icon(
                    LucideIcons.listChecks,
                    key: ValueKey('today-plan-lead-all'),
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
              rows: [
                if (entries.isEmpty) ClayListTile(title: Text(w.noBlocks)),
                for (final (i, entry) in entries.indexed) _block(entry, i),
                ClayListTile(
                  leading: const Icon(LucideIcons.clock3),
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
                if (upcoming.isEmpty) ClayListTile(title: Text(w.allClear)),
                for (final t in upcoming)
                  ClayListTile(
                    leading: Icon(
                      LucideIcons.calendarDays,
                      key: ValueKey('today-later-lead-${t.id}'),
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
                for (final (i, p) in team.indexed)
                  ClayListTile(
                    leading: ExcludeSemantics(
                      child: ClayAvatar(
                        key: ValueKey('today-team-lead-${p.id}'),
                        name: w.text(p.name),
                        size: 36,
                        tint: _tints[i % _tints.length],
                      ),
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
                rows: [
                  if (c.data.activity.isEmpty)
                    ClayListTile(title: Text(w.noActivity))
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpacing.roomy,
                        vertical: ClaySpacing.regular,
                      ),
                      child: ClayTimeline(
                        key: const ValueKey('today-feed'),
                        entries: [
                          for (final event in c.data.activity)
                            ClayTimelineEntry(
                              title: Text(
                                w.eventAction(
                                  event,
                                  c.personName(event.person),
                                ),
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
              spacing: ClaySpacing.large,
              children: items,
            );
            final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
            final week = KeyedSubtree(key: weekSpot, child: _weekCard());
            return sections([
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ClaySpacing.tight,
                children: [
                  Text(
                    '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
                    style: theme.textTheme.label.copyWith(
                      color: theme.colors.accentText,
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      w.greeting,
                      style: theme.textTheme.headline.copyWith(
                        color: theme.colors.text,
                      ),
                    ),
                  ),
                ],
              ),
              if (wide) ...[
                Table(
                  defaultVerticalAlignment:
                      TableCellVerticalAlignment.intrinsicHeight,
                  columnWidths: const {1: FixedColumnWidth(ClaySpacing.large)},
                  children: [
                    TableRow(children: [timer, const SizedBox.shrink(), week]),
                  ],
                ),
                _paired(plan, people, together: tasks.isNotEmpty),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ClaySpacing.large,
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
    ),
  );

  /// Whether the shell stands its sidebar beside Today.
  bool get _desk =>
      MediaQuery.sizeOf(context).width >= ClayMetrics.sidebarBreakpoint;

  /// A page under the desktop top bar: the page's margins, starting on the
  /// bar title's edge and running to its last key, rather than the screen's
  /// own 1080 px column centred in the leftover width.
  Widget _underBar(Widget body) {
    if (!_desk) return body;
    final media = MediaQuery.of(context);
    final margin = ClaySpacing.pageMargin(media.size.width);
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 1136 + 2 * margin),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin,
            ClaySpacing.large,
            margin,
            ClaySpacing.extraLarge + media.padding.bottom,
          ),
          child: body,
        ),
      ),
    );
  }

  /// Two sections side by side: their headings on one line, their slabs at
  /// one height when [together]. A day with nothing due keeps its plan to its
  /// own rows rather than a slab as tall as the team's.
  Widget _paired(_Section first, _Section second, {bool together = true}) {
    // Two one-row tables, not one table of two rows: each row still shares
    // one height across both columns, but in a second table row Flutter's
    // table semantics placed the list rows a header's height below where
    // they paint, so a tap through the semantics tree reached the row above.
    Widget row(Widget a, Widget b, {bool level = true}) => Table(
      defaultVerticalAlignment: level
          ? TableCellVerticalAlignment.intrinsicHeight
          : TableCellVerticalAlignment.top,
      columnWidths: const {1: FixedColumnWidth(ClaySpacing.large)},
      children: [
        TableRow(children: [a, const SizedBox.shrink(), b]),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(
          ClaySectionHeader(Text(first.header)),
          ClaySectionHeader(Text(second.header)),
        ),
        // The frames lay out before they level: the plan's reorderable list
        // is a scroll view, which can't say how tall it would be.
        if (together)
          StintColumns(
            minWidth: 0,
            spacing: ClaySpacing.large,
            children: [
              FocusTraversalGroup(key: planSpot, child: first.slab(context)),
              second.slab(context),
            ],
          )
        else
          row(
            FocusTraversalGroup(key: planSpot, child: first.slab(context)),
            second.slab(context),
            level: false,
          ),
      ],
    );
  }

  Future<String?> _showTaskChooser(WidgetBuilder builder) =>
      showClayDialog<String>(context: context, builder: builder);

  Widget _timerCard() {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final latest = c.data.activity.firstOrNull;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Future<void> pick() async {
      final title = active ? w.switchTask : w.startTimer;
      final rowHeight = 48.0 * scale.clamp(1, 1.6);
      final id = await _showTaskChooser(
        (dialog) => ClayDialog(
          title: Text(title),
          actions: [
            ClayDialogAction(
              label: Text(w.cancel),
              onPressed: () => Navigator.pop(dialog),
            ),
          ],
          content: RawCommandPalette(
            semanticLabel: title,
            maxHeight: rowHeight * (scale > 1.4 ? 3 : 5),
            commands: [
              for (final item in choices)
                RawCommand(
                  label: w.text(item.title),
                  data: item.id,
                  keywords: [c.projectName(item.project)],
                ),
            ],
            onSelected: (item) => Navigator.pop(dialog, item.data as String),
            fieldBuilder: (_, field) => ClayTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: w.search,
              semanticLabel: w.search,
              prefixIcon: const Icon(LucideIcons.search),
              onSubmitted: (_) => field.submit(),
            ),
            emptyBuilder: (_) => Padding(
              padding: const EdgeInsets.all(ClaySpacing.medium),
              child: Text(
                w.noMatches,
                style: type.secondary.copyWith(color: colors.textSecondary),
              ),
            ),
            // The search field keeps the keys; the active result takes the
            // breath of a well a Clay row takes under the pointer.
            itemBuilder: (_, item, states) => ConstrainedBox(
              constraints: BoxConstraints(minHeight: rowHeight),
              child: _ChooserRow(
                label: item.label,
                active: states.contains(WidgetState.focused),
                pressed: states.contains(WidgetState.pressed),
                arabic: w.arabic,
              ),
            ),
            layoutBuilder: (_, field, results) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ClaySpacing.small,
              children: [
                field,
                Flexible(
                  child: ClaySurface(
                    decoration: ClaySurfaceDecoration.well(
                      colors,
                      radius: context.clayTheme.shapeScheme.corners.medium,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(ClaySpacing.tight),
                      child: results,
                    ),
                  ),
                ),
              ],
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
              style: type.display.copyWith(
                fontSize: 44,
                height: 1.1,
                color: active ? colors.accentText : colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    // The timer is a slab of the look's clay; the elapsed time sits in it,
    // and a coral bead lights while it runs.
    final readout = ClaySurface(
      key: const ValueKey('today-timer-well'),
      decoration: ClaySurfaceDecoration.raised(
        colors,
        radius: context.clayTheme.shapeScheme.corners.large,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ClaySpacing.roomy,
          ClaySpacing.regular,
          ClaySpacing.roomy,
          ClaySpacing.regular,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: ClaySpacing.small,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ClaySpacing.tight,
              children: [
                Row(
                  spacing: ClaySpacing.small,
                  children: [
                    Transform.translate(
                      // Seat the bead on the label's ink, not its line box.
                      offset: Offset(0, (w.arabic ? 1 : 1.5) * scale),
                      child: SizedBox.square(
                        key: const ValueKey('today-timer-lamp'),
                        dimension: 12 * scale.clamp(1, 1.35),
                        child: AnimatedClaySurface(
                          decoration: active
                              ? ClaySurfaceDecoration.raised(
                                  colors,
                                  color: colors.accent,
                                  radius: 8,
                                )
                              : ClaySurfaceDecoration.well(colors, radius: 8),
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        active ? w.runningTimer : w.stoppedTimer,
                        key: const ValueKey('today-timer-label'),
                        style: type.label.copyWith(
                          color: active
                              ? colors.accentText
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                TweenAnimationBuilder<Color?>(
                  key: ValueKey(task?.id),
                  tween: ColorTween(
                    begin: colors.textSecondary,
                    end: colors.text,
                  ),
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  builder: (_, ink, _) => Text(
                    active ? w.text(task.title) : w.chooseTask,
                    key: const ValueKey('today-timer-title'),
                    style: type.title.copyWith(color: ink),
                  ),
                ),
                if (active)
                  Text(
                    '${c.projectName(task.project)}$_metaSep${w.since(timer.start)}',
                    style: type.secondary.copyWith(color: colors.textSecondary),
                  )
                else if (latest != null &&
                    latest.kind == ActivityKind.logged &&
                    latest.person == 'maya')
                  Text(
                    w.eventAction(latest, c.personName(latest.person)),
                    style: type.secondary.copyWith(color: colors.textSecondary),
                  )
                else if (choices.isEmpty)
                  Text(
                    w.noTimerTasks,
                    style: type.secondary.copyWith(color: colors.textSecondary),
                  ),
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
                            ClayProgressBar(
                              value: (spent.spent / spent.estimate).clamp(
                                0.0,
                                1.0,
                              ),
                              semanticLabel: w.againstEstimate,
                            ),
                            Text(
                              w.spentOfEstimate(spent.spent, spent.estimate),
                              style: type.secondary.copyWith(
                                color: colors.textSecondary,
                              ),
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
      ),
    );
    return LayoutBuilder(
      key: const ValueKey('today-timer-card'),
      builder: (ctx, box) {
        final stop = ClayButton.filled(
          key: const ValueKey('today-action-first'),
          icon: const Icon(LucideIcons.square),
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        );
        final change = ClayButton(
          key: const ValueKey('today-action-last'),
          icon: const Icon(LucideIcons.arrowLeftRight),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        );
        final buttons = active
            ? StintPair(
                first: stop,
                second: change,
                spacing: ClaySpacing.medium,
                runSpacing: ClaySpacing.small,
              )
            : ClayButton.filled(
                icon: const Icon(LucideIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ClaySpacing.regular,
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
    final colors = theme.colors, type = theme.textTheme;
    Widget stat(String key, String label, String value, ClayTint tint) =>
        ClaySurface(
          key: ValueKey('today-stat-$key'),
          decoration: ClaySurfaceDecoration.raised(
            colors,
            color: colors.tint(tint),
            radius: context.clayTheme.shapeScheme.corners.large,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.regular,
              vertical: ClaySpacing.medium,
            ),
            child: Semantics(
              label: '$label, $value',
              excludeSemantics: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.tight,
                children: [
                  Text(
                    label,
                    style: type.caption.copyWith(
                      color: colors.onColor(colors.tint(tint)),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      style: type.title.copyWith(
                        color: colors.onColor(colors.tint(tint)),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    return LayoutBuilder(
      builder: (ctx, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1);
        final count = w.number(c.openTasks.length), hours = w.duration(minutes);
        final chart = _ClayWeek(words: w, daily: daily, narrow: width < 260);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ClaySpacing.regular,
          children: [
            Table(
              defaultVerticalAlignment:
                  TableCellVerticalAlignment.intrinsicHeight,
              columnWidths: const {1: FixedColumnWidth(ClaySpacing.medium)},
              children: [
                TableRow(
                  children: [
                    stat('tasks', w.openTasks, count, ClayTint.sky),
                    const SizedBox.shrink(),
                    stat('hours', w.hoursThisWeek, hours, ClayTint.mint),
                  ],
                ),
              ],
            ),
            if (box.hasBoundedHeight)
              Expanded(child: chart)
            else
              SizedBox(
                height:
                    132 * MediaQuery.textScalerOf(ctx).scale(1).clamp(1, 1.5),
                child: chart,
              ),
          ],
        );
      },
    );
  }

  /// A row of the plan, with the width its list keeps beside it.
  Widget _planRow(Task task, double beside) {
    final tracking = c.data.timer?.taskId == task.id;
    final project = c.projectName(task.project);
    final detail = tracking ? '$project$_metaSep${w.runningTimer}' : project;
    final colors = theme.colors;
    // The list keeps the grip before the row and an inset after it.
    const end = ClaySpacing.regular;
    final grip = beside - end;
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: grip, end: end),
      row: ClayListTile(
        key: ValueKey('plan-${task.id}'),
        title: Text(w.text(task.title)),
        subtitle: Text(detail),
        checked: task.done,
        semanticLabel: '${w.text(task.title)}, $detail',
        showChevron: false,
        onTap: () => c.changeTasks([task.id], done: !task.done),
        style: ClayStyle(
          // A row's own padding, past the grip.
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(
              ClayListTile.inset + grip,
              ClaySpacing.small + 2,
              ClayListTile.inset + end,
              ClaySpacing.small + 2,
            ),
          ),
          textStyle: task.done
              ? WidgetStatePropertyAll(
                  TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: colors.textSecondary,
                  ),
                )
              : null,
          foregroundColor: tracking && !task.done
              ? WidgetStatePropertyAll(colors.accentText)
              : null,
        ),
        leading: ExcludeSemantics(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClayCheckMark(
                key: ValueKey('today-plan-lead-${task.id}'),
                value: task.done,
                states: const {},
              ),
              // The row's plate covers the list's grip, so the row draws it.
              PositionedDirectional(
                start: -(grip + 20) / 2 - ClayListTile.inset,
                top: 0,
                bottom: 0,
                child: IconTheme.merge(
                  data: IconThemeData(size: 20, color: colors.textSecondary),
                  child: Builder(
                    builder: (context) =>
                        theme.glyphs.build(context, RawGlyph.dragHandle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _block(TimeEntry entry, int index) => ClayListTile(
    leading: SizedBox.square(
      key: ValueKey('today-blocks-lead-$index'),
      dimension: 14,
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.raised(
          theme.colors,
          color: theme.colors.tint(_tints[index % _tints.length]),
          radius: 7,
        ),
      ),
    ),
    title: Text(w.text(entry.note)),
    subtitle: Text(
      '${w.timeRange(entry)}$_metaSep${c.projectName(entry.project)}',
    ),
  );
}

/// The pastels Clay paints its people and blocks in, in turn.
const _tints = [
  ClayTint.peach,
  ClayTint.sky,
  ClayTint.mint,
  ClayTint.butter,
  ClayTint.lilac,
];

/// A Today section: Clay's slab of rows under its heading, drawn as
/// [ClayGroup] draws it, so a pair can stand its two slabs at one height.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.header,
    required this.rows,
    this.lead,
  });
  final String header;
  final List<Widget> rows;

  /// A part with its own slab, set over the section's: the plan's
  /// reorderable list over the row to every task.
  final Widget? lead;

  /// The slab alone, keyed as the section, for a pair under its own headings.
  Widget slab(BuildContext context) {
    final theme = context.clayTheme;
    final first = rows.firstOrNull;
    final indent = first is ClayListTile && first.leading != null
        ? ClayListTile.leadingExtent
        : ClaySpacing.roomy;
    final surface = ClaySurface(
      key: key,
      decoration: ClaySurfaceDecoration.raised(
        theme.colors,
        radius: context.clayTheme.shapeScheme.corners.large,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) ClayGroove(indent: indent, endIndent: ClaySpacing.roomy),
            row,
          ],
        ],
      ),
    );
    if (lead == null) return surface;
    // Set beside a taller section, the slab keeps to the foot.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: ClaySpacing.medium,
      children: [lead!, surface],
    );
  }

  @override
  Widget build(BuildContext context) => lead == null
      ? ClayGroup(header: Text(header), children: rows)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [ClaySectionHeader(Text(header)), slab(context)],
        );
}

/// The week's hours as clay: each day a well with its hours raised in it,
/// today's in coral.
class _ClayWeek extends StatelessWidget {
  const _ClayWeek({
    required this.words,
    required this.daily,
    required this.narrow,
  });
  final StintWords words;
  final List<int> daily;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme;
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
    return ClaySurface(
      key: const ValueKey('today-chart'),
      decoration: ClaySurfaceDecoration.raised(
        colors,
        radius: context.clayTheme.shapeScheme.corners.large,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ClaySpacing.regular,
          ClaySpacing.medium,
          ClaySpacing.regular,
          ClaySpacing.medium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ClaySpacing.tight,
          children: [
            Text(
              words.duration(scale),
              style: theme.textTheme.caption.copyWith(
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
                          spacing: ClaySpacing.tight + 2,
                          children: [
                            Expanded(
                              child: _DayTrack(
                                key: ValueKey('today-day-slot-$i'),
                                share: minutes / scale,
                                today: addDays(week, i) == studyToday,
                              ),
                            ),
                            Text(
                              narrow
                                  ? words.weekdayNarrow(addDays(week, i))
                                  : words.weekdayShort(addDays(week, i)),
                              key: ValueKey('today-day-label-$i'),
                              style: theme.textTheme.caption.copyWith(
                                color: addDays(week, i) == studyToday
                                    ? colors.text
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
      ),
    );
  }
}

/// One day's track: a soft well, and the day's hours raised in it from the
/// floor. A day with no hours leaves the well empty.
class _DayTrack extends StatelessWidget {
  const _DayTrack({super.key, required this.share, required this.today});
  final double share;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final colors = context.clayTheme.colors;
    // The hours stand 3:1 on their well (a chart's marks): the accent at a
    // tone that reads there; today in the accent's text colour, lifted.
    final fill = today
        ? colors.accentText
        : RawPalette.readableTone(colors.accent, on: [colors.well], ratio: 3.1);
    return Center(
      child: SizedBox(
        width: 16,
        child: LayoutBuilder(
          builder: (_, box) => ClaySurface(
            decoration: ClaySurfaceDecoration.well(colors, radius: 8),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: share <= 0
                  ? const SizedBox(width: 16)
                  : SizedBox(
                      width: 16,
                      height: (box.maxHeight * share).clamp(16, box.maxHeight),
                      child: ClaySurface(
                        decoration: ClaySurfaceDecoration.raised(
                          colors,
                          color: fill,
                          radius: 8,
                        ).copyWith(shadowOpacity: today ? null : 0),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A result in the task chooser: its words, and under the keys or the
/// pointer the breath of a well, with the Enter glyph at its end.
class _ChooserRow extends StatelessWidget {
  const _ChooserRow({
    required this.label,
    required this.active,
    required this.pressed,
    required this.arabic,
  });
  final String label;
  final bool active, pressed, arabic;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme;
    final colors = theme.colors;
    final face = ClaySurfaceDecoration.flat(
      colors,
      color: active || pressed ? clayChosenFill(colors) : colors.well,
      radius: context.clayTheme.shapeScheme.corners.medium - ClaySpacing.tight,
    ).copyWith(elevation: active ? 0.25 : 0, shadowOpacity: 0);
    return AnimatedClaySurface(
      decoration: face,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpacing.medium,
          vertical: ClaySpacing.small,
        ),
        child: Row(
          spacing: ClaySpacing.small,
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.body.copyWith(color: colors.text),
              ),
            ),
            if (active)
              Icon(
                arabic
                    ? LucideIcons.cornerDownRight
                    : LucideIcons.cornerDownLeft,
                size: 16,
                color: colors.accentText,
              ),
          ],
        ),
      ),
    );
  }
}
