part of '../stint_streamline.dart';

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
      glyphKey(StreamlineIcons.info, w.takeTour, takeTour, flat: true),
      KeyedSubtree(key: commandSpot, child: command),
    ],
    scrolled((width) => dataBody(() => _todayBody(width))),
  );

  Widget _todayBody(double width) {
    // Side by side the page takes two columns of whole pixels.
    final wide = width >= 560 * em;
    final col = wide ? ((width - 16) / 2).floorToDouble() : width;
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
              ? StreamlineListTile(title: Text(w.noTasksToday))
              : StintGripList(
                  builder: (row) => StreamlineReorderableList<Task>(
                    items: tasks,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) =>
                        row((beside) => _planRow(task, beside)),
                  ),
                ),
        ),
        StreamlineListTile(
          // As wide as a row's check box (a 44 latch), so the titles share
          // their edge.
          leading: const _Lead(
            key: ValueKey('today-plan-lead-all'),
            size: 44,
            child: StreamlineIcon(StreamlineIcons.list),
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
        if (entries.isEmpty) StreamlineListTile(title: Text(w.noBlocks)),
        for (final (i, entry) in entries.indexed)
          StreamlineListTile(
            leading: _Lead(
              key: ValueKey('today-blocks-lead-$i'),
              child: _ProjectCap(project: entry.project),
            ),
            title: Text(w.text(entry.note)),
            subtitle: Text(
              '${w.timeRange(entry)}$_metaSep${c.projectName(entry.project)}',
            ),
          ),
        StreamlineListTile(
          leading: const _Lead(child: StreamlineIcon(StreamlineIcons.clock)),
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
        if (upcoming.isEmpty) StreamlineListTile(title: Text(w.allClear)),
        for (final t in upcoming)
          StreamlineListTile(
            leading: _Lead(
              key: ValueKey('today-later-lead-${t.id}'),
              child: const StreamlineIcon(StreamlineIcons.calendar),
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
          StreamlineListTile(
            // A disc grows with its initials: each stands in one box.
            leading: _Lead(
              size: 40,
              child: StreamlineAvatar(
                key: ValueKey('today-team-lead-${p.id}'),
                initials: _initials(w.text(p.name)),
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
            StreamlineListTile(title: Text(w.noActivity))
          else
            Padding(
              padding: const EdgeInsets.all(8),
              child: StreamlineTimeline(
                key: const ValueKey('today-feed'),
                entries: [
                  for (final event in c.data.activity)
                    StreamlineTimelineEntry(
                      title: w.eventAction(event, c.personName(event.person)),
                      time: w.timeAgo(event.at, time.data!),
                      subtitle: w.text(event.subject),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    final type = theme.textTheme, colors = theme.colors;
    final hello = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${w.weekday(studyToday)}$_sep${w.shortDate(studyToday)}',
          style: type.small.copyWith(color: colors.inkSoft),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            w.greeting,
            style: (wide ? type.display : type.title).copyWith(
              color: colors.ink,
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
          const SizedBox(height: 12),
          timer,
          const SizedBox(height: 12),
          week,
          const SizedBox(height: 16),
          FocusTraversalGroup(
            child: KeyedSubtree(key: planSpot, child: plan),
          ),
          const SizedBox(height: 16),
          blocks,
          const SizedBox(height: 16),
          people,
          const SizedBox(height: 16),
          feed,
          const SizedBox(height: 16),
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
        0: FixedColumnWidth(col),
        1: const FixedColumnWidth(16),
        2: FixedColumnWidth(col),
      },
      children: [
        TableRow(
          children: [
            _Column(child: a),
            const SizedBox.shrink(),
            _Column(child: b),
          ],
        ),
      ],
    );
    // The pair keeps its own width; a table given more would share the rest
    // out.
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: col * 2 + 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hello,
            const SizedBox(height: 16),
            pair(timer, week),
            const SizedBox(height: 20),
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
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: col,
                  child: _Column(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [blocks, const SizedBox(height: 20), later],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: col,
                  child: _Column(child: feed),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The timer, [width] wide: its readout on a plate, Stop and Switch task
  /// under it, the readout's edges on theirs.
  Widget _timerCard(double width) {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final latest = c.data.activity.firstOrNull;
    void pick() => showStreamlineCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final item in choices)
          StreamlineCommand(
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
        // The clock behind glass in a chrome bezel, lit while it runs. The
        // digits read left to right in every language; the window keeps to
        // the card's start.
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: StreamlineReadout(
            lit: active,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                key: const ValueKey('today-timer-digits'),
                maxLines: 1,
              ),
            ),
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
    final readout = StreamlineCard(
      key: const ValueKey('today-timer-well'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: active ? w.runningTimer : w.stoppedTimer,
                excludeSemantics: true,
                child: Text(
                  type.caps(
                    active ? w.runningTimer : w.stoppedTimer,
                    Localizations.maybeLocaleOf(context),
                  ),
                  key: const ValueKey('today-timer-label'),
                  style: type.overline.copyWith(
                    color: active ? colors.ink : colors.inkSoft,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                active ? w.text(task.title) : w.chooseTask,
                key: const ValueKey('today-timer-title'),
                style: type.body.copyWith(color: colors.ink),
              ),
              if (meta != null)
                Text(meta, style: type.small.copyWith(color: colors.inkSoft)),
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
                          StreamlineProgressBar(
                            value: (spent.spent / spent.estimate).clamp(
                              0.0,
                              1.0,
                            ),
                            semanticLabel: w.againstEstimate,
                          ),
                          Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.small.copyWith(color: colors.inkSoft),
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
            padding: const EdgeInsets.only(top: 8),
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
        // Stop is the primary key while the clock runs; Switch task the
        // chrome key beside it.
        final buttons = active
            ? StintPair(
                first: StreamlineButton.primary(
                  key: const ValueKey('today-action-first'),
                  icon: const StreamlineIcon(StreamlineIcons.stop),
                  onPressed: c.stopTimer,
                  child: Text(w.stopTimer),
                ),
                second: StreamlineButton.chrome(
                  key: const ValueKey('today-action-last'),
                  icon: const StreamlineIcon(StreamlineIcons.repeat),
                  onPressed: choices.isEmpty ? null : pick,
                  child: Text(w.switchTask),
                ),
                spacing: 8,
                runSpacing: 6,
              )
            : StreamlineButton.primary(
                icon: const StreamlineIcon(StreamlineIcons.play),
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.startTimer),
              );
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                fit: box.hasBoundedHeight ? FlexFit.tight : FlexFit.loose,
                child: readout,
              ),
              const SizedBox(height: 8),
              buttons,
            ],
          ),
        );
      },
    );
  }

  /// The week, [width] wide: two readings over the chart, each opening the
  /// place its figure comes from.
  Widget _weekCard(double width) {
    final monday = mondayOf(studyToday);
    final minutes = c.totalMinutes(monday), daily = c.dailyMinutes(monday);
    final count = w.number(c.openTasks.length), hours = w.duration(minutes);
    final half = ((width - 8) / 2).floorToDouble();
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
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Two readings of one row; at large text in a phone's column
            // each takes the row, so neither label is cut.
            if (large && width / em < 300)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [open, const SizedBox(height: 8), logged],
              )
            else
              // A label that takes a second line grows its window; the other
              // of the row stands as tall.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: half, child: open),
                    const SizedBox(width: 8),
                    SizedBox(width: half, child: logged),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (box.hasBoundedHeight)
              Expanded(child: chart)
            else
              SizedBox(height: 140 * math.min(em, 1.5), child: chart),
          ],
        ),
      ),
    );
  }

  /// A row of the plan, with the width its list keeps beside it.
  Widget _planRow(Task task, double beside) {
    final tracking = c.data.timer?.taskId == task.id;
    final title = w.text(task.title);
    // The list's margins: 4 round a row and 12 before its words.
    const start = 12.0;
    final grip = beside - 8 - start;
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: start, end: grip),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: StreamlineListTile(
            title: Text(
              title,
              style: task.done
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: theme.colors.inkSoft,
                    )
                  : null,
            ),
            subtitle: Text(c.projectName(task.project)),
            onTap: () => c.changeTasks([task.id], done: !task.done),
            // The row is the one target: its box shows the state the row's
            // own press sets.
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: start),
              child: _Lead(
                key: ValueKey('today-plan-lead-${task.id}'),
                child: ExcludeSemantics(
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: StreamlineCheckbox(
                        value: task.done,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // The running task's own timer mark at the row's end.
            trailing: Padding(
              padding: EdgeInsetsDirectional.only(end: grip),
              child: tracking
                  ? Semantics(
                      label: w.runningTimer,
                      child: StreamlineIcon(
                        StreamlineIcons.timer,
                        key: const ValueKey('today-plan-running'),
                        color: theme.colors.accent,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reading of the week on a plate: its measure over its figure. Pressed,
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
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    return StreamlineCard(
      padding: const EdgeInsets.all(4),
      child: StreamlineListTile(
        title: Text(
          label,
          style: theme.textTheme.small.copyWith(color: c.inkSoft),
          maxLines: 2,
        ),
        subtitle: Text(
          value,
          style: theme.textTheme.title.copyWith(color: c.ink),
          maxLines: 2,
        ),
        onTap: onTap,
      ),
    );
  }
}

/// The week's hours in the look's bar chart, in a card: today's day marked
/// as the chart marks one (the accent under a chrome cap, its name bold),
/// each day under its short name, or its letter where the short names would
/// crowd, so none is thinned out. A screen reader hears each day's hours.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.words, required this.daily});
  final StintWords words;
  final List<int> daily;

  @override
  Widget build(BuildContext context) {
    final w = words;
    final week = mondayOf(studyToday);
    final days = [for (var i = 0; i < 7; i++) addDays(week, i)];
    final type = StreamlineTheme.of(context).textTheme;
    // The chart's names: its small type at 12.5, bold for today.
    final names = type.small.copyWith(
      fontSize: MediaQuery.textScalerOf(context).scale(12.5),
      height: 1.2,
      fontWeight: FontWeight.w700,
    );
    final most = daily.fold(60, (a, b) => a > b ? a : b);
    final values = [
      for (final (i, day) in days.indexed)
        '${w.weekday(day)} ${w.duration(daily[i])}',
    ];
    // The chart is its own instrument in its own chrome: no card round it.
    return LayoutBuilder(
      key: const ValueKey('today-chart'),
      builder: (context, box) {
        // A day's band: the plot (the chart's insets and its figures'
        // gutter off) over seven; the chart thins names closer than 8.
        final gutter = textWidth(context, w.duration(most), names) + 12;
        final band = (box.maxWidth - 14 - 18 - gutter) / 7;
        final narrow = days.any(
          (day) => textWidth(context, w.weekdayShort(day), names) > band - 9,
        );
        return StreamlineBarChart(
          categories: [
            for (final day in days)
              narrow ? w.weekdayNarrow(day) : w.weekdayShort(day),
          ],
          series: [
            StreamlineChartSeries(
              label: w.logged,
              points: [
                for (final (i, m) in daily.indexed)
                  StreamlineChartPoint(i.toDouble(), m / 60),
              ],
            ),
          ],
          highlightedIndex: days.indexOf(studyToday),
          formatY: (hours) => w.duration((hours * 60).round()),
          semanticLabel: w.logged,
          semanticSummary: values.join(w.listSeparator),
          height: box.maxHeight,
        );
      },
    );
  }
}
