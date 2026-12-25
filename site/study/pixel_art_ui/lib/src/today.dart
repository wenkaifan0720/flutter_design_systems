part of '../stint_pixel_art.dart';

extension _Today on _WorkspaceState {
  /// The separator inside a meta line: a middle dot, or in Arabic the Arabic
  /// comma, because a middle dot beside Arabic-Indic figures reads as a zero.
  String get _sep => w.arabic ? '، ' : ' · ';

  /// The separator inside a list or timer meta line. At large text such a
  /// line wraps anyway, so its two parts take a line each rather than one
  /// breaking at the separator.
  String get _metaSep => large ? '\n' : _sep;

  Widget today() => screen(
    w.today,
    actions: [
      glyphKey(PixelIcons.info, w.takeTour, takeTour, flat: true),
      KeyedSubtree(key: commandSpot, child: command),
    ],
    scrolled((width) => dataBody(() => _todayBody(width))),
  );

  Widget _todayBody(int width) {
    // Side by side the page takes two columns of even art pixels, so each
    // halves again on the grid: the timer's keys, the week's readings.
    final wide = grid.art(width) >= 560 * em;
    final col = wide ? (width - 8) ~/ 4 * 2 : width;
    final tasks = c.todayTasks;
    // The plan in Maya's order: a row moves by its grip, a long press
    // anywhere on it, or Alt and an arrow.
    final plan = _Group(
      key: const ValueKey('today-plan-face'),
      header: w.todaysPlan,
      rows: [
        // Tab walks the whole list, grips and rows, before the row
        // under it.
        FocusTraversalGroup(
          key: const ValueKey('today-plan'),
          child: tasks.isEmpty
              ? PixelListTile(title: Text(w.noTasksToday))
              : StintGripList(
                  builder: (row) => PixelReorderableList<Task>(
                    items: tasks,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) =>
                        row((beside) => _planRow(task, beside)),
                  ),
                ),
        ),
        PixelListTile(
          leading: const _Lead(
            key: ValueKey('today-plan-lead-all'),
            child: PixelIcon(PixelIcons.tasks),
          ),
          title: Text(w.viewTasks),
          subtitle: stintText(
            tasks.isEmpty
                ? null
                : w.progress(tasks.where((t) => t.done).length, tasks.length),
          ),
          onTap: () => go(Place.tasks),
        ),
      ],
    );
    final entries = c.todayBlocks;
    final blocks = _Group(
      key: const ValueKey('today-blocks'),
      header: w.timeBlocks,
      rows: [
        if (entries.isEmpty) PixelListTile(title: Text(w.noBlocks)),
        for (final (i, entry) in entries.indexed)
          PixelListTile(
            leading: _Lead(
              key: ValueKey('today-blocks-lead-$i'),
              child: _ProjectCap(project: entry.project),
            ),
            title: Text(w.text(entry.note)),
            subtitle: Text(
              '${w.timeRange(entry)}$_metaSep${c.projectName(entry.project)}',
            ),
          ),
        PixelListTile(
          leading: const _Lead(child: PixelIcon(PixelIcons.clock)),
          title: Text(w.seeTime),
          onTap: () => go(Place.time),
        ),
      ],
    );
    final upcoming = c.laterThisWeek;
    final later = _Group(
      key: const ValueKey('today-later'),
      header: w.laterThisWeek,
      rows: [
        if (upcoming.isEmpty) PixelListTile(title: Text(w.allClear)),
        for (final t in upcoming)
          PixelListTile(
            leading: _Lead(
              key: ValueKey('today-later-lead-${t.id}'),
              child: const PixelIcon(PixelIcons.calendar),
            ),
            title: Text(w.text(t.title)),
            subtitle: Text(
              '${w.weekday(t.due)}$_metaSep${c.projectName(t.project)}',
            ),
            onTap: () => open(t),
          ),
      ],
    );
    final people = _Group(
      key: const ValueKey('today-team'),
      header: w.teamActivity,
      rows: [
        for (final p in team)
          PixelListTile(
            // A disc grows with its initials: each stands in one box.
            leading: _Lead(
              size: 24,
              child: PixelAvatar(
                key: ValueKey('today-team-lead-${p.id}'),
                initials: _initials(w.text(p.name)),
                tone: _tone(p.id),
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
      builder: (_, time) => _Group(
        header: w.recentActivity,
        rows: [
          if (c.data.activity.isEmpty)
            PixelListTile(title: Text(w.noActivity))
          else
            Padding(
              padding: const EdgeInsets.all(8),
              // Pixel sets its own type sizes, so the time is measured: past a third
              // of the column it goes under the subject.
              child: LayoutBuilder(
                builder: (context, box) {
                  final caption = PixelTheme.of(context).textTheme.caption;
                  final large =
                      c.data.activity
                          .map(
                            (e) => textWidth(
                              context,
                              w.timeAgo(e.at, time.data!),
                              caption,
                            ),
                          )
                          .fold<double>(0, (a, b) => a > b ? a : b) >
                      box.maxWidth / 3;
                  return PixelTimeline(
                    key: const ValueKey('today-feed'),
                    entries: [
                      for (final event in c.data.activity)
                        PixelTimelineEntry(
                          title: w.eventAction(
                            event,
                            c.personName(event.person),
                          ),
                          // The time stands at the title's end, or under the
                          // subject where large text leaves it no room there.
                          time: large ? null : w.timeAgo(event.at, time.data!),
                          subtitle: large
                              ? '${w.text(event.subject)}\n${w.timeAgo(event.at, time.data!)}'
                              : w.text(event.subject),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
    final type = theme.textTheme, colors = theme.colors;
    final hello = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelText(
          '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
          style: type.caption.copyWith(color: colors.textMuted),
        ),
        const PixelGapY(2),
        Semantics(
          header: true,
          child: PixelText(
            w.greeting,
            style: (wide ? type.display : type.title).copyWith(
              color: colors.text,
            ),
          ),
        ),
      ],
    );
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard(col));
    final week = KeyedSubtree(key: weekSpot, child: _weekCard(col));
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hello,
          const PixelGapY(6),
          timer,
          const PixelGapY(6),
          week,
          const PixelGapY(8),
          FocusTraversalGroup(
            child: KeyedSubtree(key: planSpot, child: plan),
          ),
          const PixelGapY(8),
          blocks,
          const PixelGapY(8),
          people,
          const PixelGapY(8),
          feed,
          const PixelGapY(8),
          later,
        ],
      );
    }
    // Two one-row tables, not one table of two rows: each row still shares
    // one height across both columns, but in a second table row Flutter's
    // table semantics placed the list rows a header's height below where
    // they paint, so a tap through the semantics tree reached the row above.
    Widget pair(Widget a, Widget b, {bool level = true}) => Table(
      defaultVerticalAlignment: level
          ? TableCellVerticalAlignment.intrinsicHeight
          : TableCellVerticalAlignment.top,
      columnWidths: {
        0: FixedColumnWidth(grid.art(col)),
        1: FixedColumnWidth(grid.art(8)),
        2: FixedColumnWidth(grid.art(col)),
      },
      children: [
        TableRow(children: [a, const SizedBox.shrink(), b]),
      ],
    );
    // The pair keeps its own width; a table given more would share the rest
    // out and take its columns off the art grid.
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: grid.art(col * 2 + 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hello,
            const PixelGapY(8),
            pair(timer, week),
            const PixelGapY(10),
            // The plan and the team under headings on one line, their windows at
            // one height; a day with nothing due keeps its plan to its rows.
            pair(_SectionHead(plan.header!), _SectionHead(people.header!)),
            // The faces lay out before they level: the plan's reorderable list is
            // a scroll view, which can't say how tall it would be.
            if (tasks.isNotEmpty)
              StintColumns(
                minWidth: 0,
                spacing: 16,
                children: [
                  KeyedSubtree(
                    key: planSpot,
                    child: plan.face(key: plan.key),
                  ),
                  people.face(key: people.key),
                ],
              )
            else
              pair(
                KeyedSubtree(
                  key: planSpot,
                  child: plan.face(key: plan.key),
                ),
                people.face(key: people.key),
                level: false,
              ),
            const PixelGapY(10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: grid.art(col),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [blocks, const PixelGapY(10), later],
                  ),
                ),
                const PixelGapX(8),
                SizedBox(width: grid.art(col), child: feed),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The timer, [width] art pixels wide: its readout in a window, Stop and
  /// Switch task under it, the readout's edges on theirs.
  Widget _timerCard(int width) {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final latest = c.data.activity.firstOrNull;
    final face = PixelFace.ofFamily(type.caption.fontFamily) ?? PixelFace.ten;
    final fontPixel = math.max(
      1,
      (type.caption.fontSize! / grid.art(face.em)).round(),
    );
    final tall = pixelTallScript(Localizations.maybeLocaleOf(context));
    void pick() => showPixelCommandPalette(
      context,
      hintText: w.search,
      emptyText: w.noMatches,
      commands: [
        for (final item in choices)
          PixelCommand(
            label: w.text(item.title),
            group: active ? w.switchTask : w.startTimer,
            keywords: [c.projectName(item.project)],
            onPressed: () => c.track(item.id),
          ),
      ],
    );

    Widget clock(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: PixelText(
          value,
          key: const ValueKey('today-timer-digits'),
          // The digits in their order, at the line's start in Arabic too.
          textDirection: TextDirection.ltr,
          fit: true,
          maxLines: 1,
          style: type.display.copyWith(
            color: !active
                ? colors.textMuted
                : colors.isDark
                ? colors.fill.face
                : colors.text,
          ),
        ),
      );
    }

    final meta = active
        ? '${c.projectName(task.project)}$_metaSep${w.since(timer.start)}'
        : latest != null &&
              latest.kind == ActivityKind.logged &&
              latest.person == 'maya'
        ? w.eventAction(latest, c.personName(latest.person))
        : choices.isEmpty
        ? w.noTimerTasks
        : null;
    final readout = PixelCard(
      key: const ValueKey('today-timer-well'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // The lamp centres on the label's ink: Latin caps and
                  // descenders sit a font pixel and a half below the middle
                  // of the tight caption line, Unifont's taller scripts half
                  // an art pixel above it.
                  Padding(
                    padding: tall
                        ? EdgeInsets.only(bottom: grid.art(1))
                        : EdgeInsets.only(top: grid.art(3 * fontPixel)),
                    child: _Lamp(
                      key: const ValueKey('today-timer-lamp'),
                      lit: active,
                    ),
                  ),
                  const PixelGapX(3),
                  Flexible(
                    child: PixelText(
                      active ? w.runningTimer : w.stoppedTimer,
                      key: const ValueKey('today-timer-label'),
                      style: type.caption.copyWith(
                        color: !active
                            ? colors.textMuted
                            : colors.isDark
                            ? colors.success.light
                            : colors.success.shade,
                      ),
                    ),
                  ),
                ],
              ),
              const PixelGapY(3),
              PixelText(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.body.copyWith(color: colors.text),
              ),
              if (meta != null)
                PixelText(
                  meta,
                  style: type.caption.copyWith(color: colors.textMuted),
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
                          PixelProgressBar(
                            value: (spent.spent / spent.estimate).clamp(
                              0.0,
                              1.0,
                            ),
                            semanticLabel: w.againstEstimate,
                          ),
                          Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.caption.copyWith(
                              color: colors.textMuted,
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
          Padding(
            padding: EdgeInsets.only(top: grid.art(4)),
            child: timer == null
                ? clock(c.repository.now())
                : StreamBuilder<DateTime>(
                    stream: c.ticks(const Duration(seconds: 1)),
                    initialData: c.repository.now(),
                    builder: (_, time) => clock(time.data!),
                  ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      key: const ValueKey('today-timer-card'),
      builder: (ctx, box) {
        // Stop is the primary key while the clock runs; Switch task a key
        // beside it.
        final buttons = active
            ? StintPair(
                first: PixelButton.primary(
                  key: const ValueKey('today-action-first'),
                  icon: const PixelIcon(PixelIcons.stop),
                  onPressed: c.stopTimer,
                  child: Text(w.stopTimer),
                ),
                second: PixelButton(
                  key: const ValueKey('today-action-last'),
                  icon: const PixelIcon(PixelIcons.swap),
                  onPressed: choices.isEmpty ? null : pick,
                  child: Text(w.switchTask),
                ),
                spacing: grid.art(4),
                runSpacing: grid.art(3),
              )
            : PixelButton.primary(
                icon: const PixelIcon(PixelIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return SizedBox(
          width: grid.art(width),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                fit: box.hasBoundedHeight ? FlexFit.tight : FlexFit.loose,
                child: readout,
              ),
              const PixelGapY(4),
              buttons,
            ],
          ),
        );
      },
    );
  }

  /// The week, [width] art pixels wide: two readings over the chart, each
  /// opening the place its figure comes from.
  Widget _weekCard(int width) {
    final monday = mondayOf(studyToday);
    final minutes = c.totalMinutes(monday), daily = c.dailyMinutes(monday);
    final count = w.number(c.openTasks.length), hours = w.duration(minutes);
    final half = (width - 4) ~/ 2;
    final open = _Reading(
      key: const ValueKey('today-stat-tasks'),
      label: w.openTasks,
      value: count,
      onTap: () => go(Place.tasks),
    );
    final logged = _Reading(
      key: const ValueKey('today-stat-hours'),
      label: w.hoursThisWeek,
      value: hours,
      onTap: () => go(Place.time),
    );
    final chart = _WeekChart(words: w, daily: daily);
    return LayoutBuilder(
      builder: (ctx, box) => SizedBox(
        width: grid.art(width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Two readings of one row; at large text in a phone's column
            // each takes the row, so neither label is cut.
            if (large && width / em < 150)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [open, const PixelGapY(4), logged],
              )
            else
              // A label that takes a second line grows its window; the other
              // of the row stands as tall.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: grid.art(half), child: open),
                    const PixelGapX(4),
                    SizedBox(width: grid.art(half), child: logged),
                  ],
                ),
              ),
            const PixelGapY(4),
            if (box.hasBoundedHeight)
              Expanded(child: chart)
            else
              SizedBox(height: grid.art(70) * math.min(em, 1.5), child: chart),
          ],
        ),
      ),
    );
  }

  /// A row of the plan, with the width its list keeps beside it.
  Widget _planRow(Task task, double beside) {
    final tracking = c.data.timer?.taskId == task.id;
    final title = w.text(task.title);
    // The list's own padding round its rows.
    final edge = grid.art(3);
    return StintRow(
      reach: EdgeInsetsDirectional.fromSTEB(edge, edge, beside - edge, edge),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: PixelListTile(
            title: Text(
              title,
              style: task.done
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: theme.colors.textMuted,
                    )
                  : null,
            ),
            subtitle: Text(c.projectName(task.project)),
            onTap: () => c.changeTasks([task.id], done: !task.done),
            // A row's own padding, clear of the grip.
            style: PixelStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(
                  2 * edge,
                  2 * edge,
                  beside,
                  2 * edge,
                ),
              ),
            ),
            // The row is the one target: its box shows the state the row's
            // own press sets.
            leading: _Lead(
              key: ValueKey('today-plan-lead-${task.id}'),
              // The box drawn without a target of its own.
              child: RawTapTargetScope(
                targets: const RawTapTargets(
                  touch: Size.zero,
                  pointer: Size.zero,
                ),
                child: ExcludeSemantics(
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: PixelCheckbox(value: task.done, onChanged: (_) {}),
                    ),
                  ),
                ),
              ),
            ),
            // The running task's own lamp, lit at the row's end.
            trailing: tracking
                ? Semantics(
                    label: w.runningTimer,
                    child: const _Lamp(
                      key: ValueKey('today-plan-running'),
                      lit: true,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// A reading of the week in a window: its measure over its figure. Pressed,
/// it opens the place the figure comes from.
class _Reading extends StatelessWidget {
  const _Reading({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label, value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    return PixelCard(
      padding: 5,
      semanticLabel: '$label, $value',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelText(
            label,
            style: theme.textTheme.caption.copyWith(color: c.textMuted),
            maxLines: 2,
          ),
          const PixelGapY(1),
          // Hours and minutes in Chinese take a line each.
          PixelText(
            value,
            style: theme.textTheme.title.copyWith(color: c.text),
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

/// The week's hours as stepped bars over dotted rules, today's in the fill
/// colour, each day over its name.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.words, required this.daily});
  final StintWords words;
  final List<int> daily;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors, grid = PixelGrid.of(context);
    final week = mondayOf(studyToday);
    final maximum = daily.fold(480, (a, b) => a > b ? a : b);
    final scale = ((maximum + 479) ~/ 480) * 480;
    final label = theme.textTheme.caption;
    final tall = pixelTallScript(Localizations.maybeLocaleOf(context));
    return PixelCard(
      key: const ValueKey('today-chart'),
      padding: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelText(
            words.duration(scale),
            style: label.copyWith(color: c.textMuted),
          ),
          const PixelGapY(2),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                // Seven days of whole art pixels that fill the plot, the
                // first few a pixel wider where it does not divide.
                final room = grid.floor(box.maxWidth), day = room ~/ 7;
                final narrow =
                    [
                      for (var i = 0; i < 7; i++)
                        words.weekdayShort(addDays(week, i)),
                    ].any(
                      (name) => textWidth(context, name, label) > grid.art(day),
                    );
                return Row(
                  children: [
                    for (final (i, minutes) in daily.indexed)
                      SizedBox(
                        width: grid.art(day + (i < room % 7 ? 1 : 0)),
                        child: Semantics(
                          label:
                              '${words.weekday(addDays(week, i))}, ${words.duration(minutes)}',
                          excludeSemantics: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _DaySlot(
                                  key: ValueKey('today-day-slot-$i'),
                                  share: minutes / scale,
                                  today: addDays(week, i) == studyToday,
                                  bar: day ~/ 2,
                                ),
                              ),
                              const PixelGapY(2),
                              // The pixel face spaces each glyph after it, so
                              // Latin ink sits half a pixel toward the start
                              // of its box: the box starts a pixel in.
                              // Unifont's taller scripts space both sides.
                              Padding(
                                padding: tall
                                    ? EdgeInsets.zero
                                    : EdgeInsetsDirectional.only(
                                        start: grid.art(1),
                                      ),
                                child: PixelDeviceBox(
                                  alignment: Alignment.topCenter,
                                  child: Text(
                                    narrow
                                        ? words.weekdayNarrow(addDays(week, i))
                                        : words.weekdayShort(addDays(week, i)),
                                    key: ValueKey('today-day-label-$i'),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    style: label.copyWith(
                                      color: addDays(week, i) == studyToday
                                          ? c.text
                                          : c.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One day of the chart: its stretch of the rules and the base line, and its
/// hours risen from the base as a stepped bar about [bar] art pixels wide.
class _DaySlot extends StatelessWidget {
  const _DaySlot({
    super.key,
    required this.share,
    required this.today,
    required this.bar,
  });
  final double share;
  final bool today;
  final int bar;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    return PixelPaint(
      painter: (canvas) {
        final h = canvas.height - 1;
        // The rules' dots keep one step from day to day, on the view's grid.
        for (var q = 0; q < 4; q++) {
          final y = (h * q / 4).round();
          for (var x = 0; x < canvas.width; x++) {
            if ((canvas.gridX + x) % 3 == 0) {
              canvas.rect(x, y, 1, 1, c.textFaint);
            }
          }
        }
        canvas.rect(0, h, canvas.width, 1, c.textMuted);
        final bw = bar.clamp(4, 14), bh = (h * share.clamp(0.0, 1.0)).round();
        if (bh <= 0) return;
        final x = (canvas.width - bw) ~/ 2;
        final r = today ? c.fill : c.key;
        final s = PixelShape.box(bw, bh, PixelCorners.small);
        canvas.shape(s, r.face, dx: x, dy: h - bh);
        if (theme.effects.bevels) {
          final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
          canvas
            ..runs(light, r.light, dx: x, dy: h - bh)
            ..runs(shade, r.shade, dx: x, dy: h - bh);
        }
        canvas.runs(s.outline(), r.edge, dx: x, dy: h - bh);
      },
    );
  }
}
