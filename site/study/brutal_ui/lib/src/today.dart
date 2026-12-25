part of '../stint_brutal.dart';

extension _Today on _StudioState {
  // The hard keyboard shadow replaces ink on a raised key and paper on
  // a flat one. Give the orange enough contrast against both surfaces.
  Color _controlSignal(BrutalColors colors) => Color.lerp(
    colors.signal,
    colors.onSignal,
    colors.brightness == Brightness.dark ? .17 : .05,
  )!;

  Widget today() {
    final theme = context.brutalTheme;
    return BrutalScreen(
      topBar: bar(w.today, tour: true),
      body: loaded(
        () => LayoutBuilder(
          builder: (ctx, space) {
            final scale = MediaQuery.textScalerOf(ctx).scale(1);
            final wide = space.maxWidth / scale >= 540;
            final plan = c.todayTasks;
            final week = mondayOf(studyToday);
            final roster = BrutalListGroup(
              header: Text(w.teamActivity),
              children: [
                for (final person in team)
                  BrutalListTile(
                    leading: ExcludeSemantics(
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        // The tile seats its leading in a 24 square, where
                        // the initials were 6 px specks and Arabic ones ran
                        // past the box: the face stands 32 over that seat,
                        // its words still on the list's line.
                        child: OverflowBox(
                          maxWidth: 32,
                          maxHeight: 32,
                          child: BrutalAvatar(
                            key: ValueKey('today-team-lead-${person.id}'),
                            name: w.text(person.name),
                            // The screen's one colour block is the timer:
                            // the people are white faces on the rule.
                            style: BrutalStyle(
                              backgroundColor: WidgetStatePropertyAll(
                                theme.colors.surface,
                              ),
                            ),
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    title: Text(w.text(person.name)),
                    subtitle: Text(switch (c.currentTask(person.id)) {
                      final task? => w.text(task.title),
                      null => w.notTracking,
                    }),
                  ),
              ],
            );
            // The plan is Maya's to order: its rows move by their grips, the
            // way to every task stands under them.
            final agenda = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Column(
                  key: const ValueKey('today-plan'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrutalSectionHeader(Text(w.todaysPlan)),
                    if (plan.isEmpty)
                      BrutalListGroup(
                        children: [
                          BrutalListTile(
                            title: Text(w.noTasks),
                            subtitle: Text(w.noTasksToday),
                          ),
                        ],
                      )
                    else
                      BrutalReorderableList<Task>(
                        items: plan,
                        labelOf: (task) => w.text(task.title),
                        onReorder: c.movePlan,
                        itemBuilder: (_, task) => _planTask(task),
                      ),
                  ],
                ),
                BrutalListGroup(
                  children: [
                    BrutalListTile(
                      leading: const Icon(
                        LucideIcons.listChecks,
                        key: ValueKey('today-plan-lead-all'),
                      ),
                      title: Text(w.viewTasks),
                      subtitle: stintText(
                        plan.isEmpty
                            ? null
                            : w.progress(
                                plan.where((t) => t.done).length,
                                plan.length,
                              ),
                      ),
                      onTap: () => go(Place.tasks),
                    ),
                  ],
                ),
              ],
            );
            final blocks = BrutalListGroup(
              header: Text('${w.timeBlocks}${w.dot}${w.teamName}'),
              children: [
                if (c.todayBlocks.isEmpty)
                  BrutalListTile(title: Text(w.noBlocks)),
                for (final (i, block) in c.todayBlocks.indexed)
                  BrutalListTile(
                    leading: Icon(
                      LucideIcons.clock3,
                      key: ValueKey('today-blocks-lead-$i'),
                    ),
                    title: Text(w.timeRange(block)),
                    subtitle: Text(
                      '${w.text(block.note)}${w.dot}${_whole(c.projectName(block.project))}',
                    ),
                  ),
              ],
            );
            final later = BrutalListGroup(
              header: Text(w.laterThisWeek),
              children: [
                if (c.laterThisWeek.isEmpty)
                  BrutalListTile(title: Text(w.allClear)),
                for (final task in c.laterThisWeek)
                  BrutalListTile(
                    leading: Icon(
                      LucideIcons.calendarDays,
                      key: ValueKey('today-later-lead-${task.id}'),
                    ),
                    title: Text(w.text(task.title)),
                    subtitle: Text(
                      '${w.weekday(task.due)}${w.dot}${_whole(c.projectName(task.project))}',
                    ),
                    onTap: () => open(task),
                  ),
              ],
            );
            final feed = StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(minutes: 1)),
              initialData: c.repository.now(),
              // The activity reads down one rail, newest first.
              builder: (_, snapshot) => BrutalListGroup(
                header: Text(w.recentActivity),
                children: [
                  if (c.data.activity.isEmpty)
                    BrutalListTile(title: Text(w.noActivity))
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: BrutalTimeline(
                        key: const ValueKey('today-feed'),
                        entries: [
                          for (final event in c.data.activity)
                            BrutalTimelineEntry(
                              title: Text(
                                w.eventAction(
                                  event,
                                  c.personName(event.person),
                                ),
                              ),
                              time: Text(
                                _whole(w.timeAgo(event.at, snapshot.data!)),
                              ),
                              body: Text(w.text(event.subject)),
                              done: true,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
            Widget stack(List<Widget> sections) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: sections,
            );
            final timer = KeyedSubtree(key: timerSpot, child: _trackingBlock());
            final figures = KeyedSubtree(
              key: weekSpot,
              child: _weekFigures(week),
            );
            final planned = KeyedSubtree(key: planSpot, child: agenda);
            return stack([
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}'
                        .toUpperCase(),
                    style: theme.textTheme.caption,
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      w.greeting,
                      style: space.maxWidth / scale < 260
                          ? theme.textTheme.headline
                          : theme.textTheme.display,
                    ),
                  ),
                ],
              ),
              if (wide)
                _BrutalPair(first: timer, second: figures, gap: 24)
              else ...[
                timer,
                figures,
              ],
              if (wide) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 24,
                  children: [
                    Expanded(child: planned),
                    Expanded(child: roster),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 24,
                  children: [
                    Expanded(child: stack([blocks, later])),
                    Expanded(child: feed),
                  ],
                ),
              ] else ...[
                planned,
                blocks,
                roster,
                feed,
                later,
              ],
            ]);
          },
        ),
      ),
    );
  }

  Widget _planTask(Task task) {
    final theme = context.brutalTheme, colors = theme.colors;
    final name = w.text(task.title), project = c.projectName(task.project);
    final running = c.data.timer?.taskId == task.id;
    final large = largeText(context);
    // The task the timer runs on says so at its end, as Brutal labels a
    // state: a tag set in paper on ink, never more than a third of the row.
    // Large text sets it under the project, so the title keeps the row.
    // A third of the row it stands in, beside the grip that moves it.
    Widget? tagIn(double row) => running
        ? ConstrainedBox(
            key: const ValueKey('today-plan-running'),
            constraints: BoxConstraints(
              maxWidth: large ? double.infinity : row / 3,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: BrutalTag(
                Text(w.runningTimer),
                tone: BrutalTagTone.strong,
              ),
            ),
          )
        : null;
    return LayoutBuilder(
      builder: (context, row) {
        final tag = tagIn(row.maxWidth);
        return RawButton(
          key: ValueKey('plan-${task.id}'),
          checked: task.done,
          role: RawButtonRole.checkbox,
          semanticLabel: [
            name,
            project,
            if (running) w.runningTimer,
          ].join(', '),
          excludeSemantics: true,
          onPressed: () => c.changeTasks([task.id], done: !task.done),
          builder: (_, states, _) {
            final depressed = states.contains(WidgetState.pressed);
            final focused = states.contains(WidgetState.focused);
            final ticked = task.done != depressed;
            return BrutalListTile(
              title: Text(name),
              subtitle: large && tag != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [Text(project), tag],
                    )
                  : Text(project),
              trailing: large ? null : tag,
              style: BrutalStyle(
                textStyle: WidgetStatePropertyAll(
                  TextStyle(
                    decoration: task.done
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              leading: AnimatedBrutalSurface(
                key: ValueKey('today-plan-lead-${task.id}'),
                decoration: BrutalSurfaceDecoration(
                  fill: ticked ? colors.foreground : colors.surface,
                  foreground: ticked ? colors.paper : colors.foreground,
                  border: colors.foreground,
                  shadow: focused || states.contains(WidgetState.hovered)
                      ? _controlSignal(colors)
                      : const Color(0x00000000),
                  travel: depressed ? 1 : 0,
                ),
                child: Center(
                  child: ticked
                      ? Icon(LucideIcons.check, size: 17, color: colors.paper)
                      : null,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _trackingBlock() {
    final theme = context.brutalTheme;
    final type = theme.textTheme,
        timer = c.data.timer,
        task = c.currentTask('maya');
    final active = timer != null && task != null;
    final ink = active ? theme.colors.onBlock : theme.colors.foreground;
    final wellColor = active ? theme.colors.lead : theme.colors.surface;
    final lastEntry = c.data.activity.firstOrNull;
    final saved =
        !active &&
            lastEntry != null &&
            lastEntry.person == 'maya' &&
            lastEntry.kind == ActivityKind.logged
        ? lastEntry
        : null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final label = active ? w.switchTask : w.startTimer;
    Future<void> pick() async {
      final selected = await _raise<String>(
        context,
        (dialog) => BrutalSheet(
          title: Text(label),
          closeLabel: w.cancel,
          onClose: () => Navigator.pop(dialog),
          child: RawCommandPalette(
            semanticLabel: label,
            commands: [
              for (final item in choices)
                RawCommand(
                  label: w.text(item.title),
                  group: c.projectName(item.project),
                  data: item.id,
                ),
            ],
            onSelected: (command) =>
                Navigator.pop(dialog, command.data! as String),
            fieldBuilder: (_, field) => ListenableBuilder(
              listenable: field.focusNode,
              builder: (_, child) => AnimatedBrutalSurface(
                decoration: BrutalSurfaceDecoration(
                  fill: theme.colors.surface,
                  border: theme.colors.foreground,
                  borderWidth: 0,
                  foreground: theme.colors.foreground,
                  shadow: field.focusNode.hasFocus
                      ? _controlSignal(theme.colors)
                      : const Color(0x00000000),
                ),
                child: child,
              ),
              // Keep the field's ink edge and let its focus fall down and to
              // the end, on the same hard shadow as the key that opened it.
              child: ClipRect(
                child: BrutalTextField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: w.search,
                  semanticLabel: w.search,
                  prefixIcon: const Icon(LucideIcons.search),
                  onEditingComplete: field.submit,
                ),
              ),
            ),
            groupBuilder: (_, group) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
              child: Text(group.toUpperCase(), style: type.caption),
            ),
            itemBuilder: (_, command, states) {
              final highlighted = states.contains(WidgetState.focused);
              return BrutalMenuRow(
                label: Text(command.label),
                icon: Icon(LucideIcons.play),
                states: {
                  ...states.difference(const {WidgetState.focused}),
                  if (highlighted) WidgetState.selected,
                },
                style: highlighted
                    ? BrutalStyle(
                        backgroundColor: WidgetStatePropertyAll(
                          theme.colors.lead,
                        ),
                      )
                    : null,
              );
            },
            emptyBuilder: (_) => Padding(
              padding: const EdgeInsets.all(12),
              child: Text(w.noMatches, style: type.secondary),
            ),
          ),
        ),
      );
      if (mounted && selected != null) c.track(selected);
    }

    Widget digits(DateTime now) {
      final value = saved == null
          ? w.elapsed(
              timer == null ? Duration.zero : now.difference(timer.start),
            )
          : w.duration(saved.minutes);
      return Semantics(
        identifier: 'stint-elapsed',
        label: saved == null
            ? w.elapsedLabel(value)
            : '${w.entrySaved}, $value',
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            key: const ValueKey('today-timer-digits'),
            textDirection: saved == null
                ? TextDirection.ltr
                : Directionality.of(context),
            style: type.display.copyWith(
              fontSize: 48,
              height: 1,
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    final status = Row(
      spacing: 8,
      children: [
        SizedBox.square(
          dimension: 12,
          child: AnimatedBrutalSurface(
            key: const ValueKey('today-timer-lamp'),
            decoration: BrutalSurfaceDecoration(
              fill: active ? ink : wellColor,
              border: ink,
              foreground: ink,
            ),
          ),
        ),
        Expanded(
          child: Text(
            (active ? w.runningTimer : w.stoppedTimer).toUpperCase(),
            key: const ValueKey('today-timer-label'),
            style: type.caption.copyWith(color: ink),
          ),
        ),
      ],
    );
    final readout = timer == null
        ? digits(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, snapshot) => digits(snapshot.data!),
          );
    Widget key(
      String action,
      String text,
      VoidCallback? press, {
      required bool primary,
    }) => _raisedControl(
      action,
      text,
      press,
      signal: primary,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: theme.controlHeight - 2 * theme.borderWidth,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Builder(
              builder: (ctx) => Text(
                text,
                textAlign: TextAlign.center,
                style: type.label.copyWith(
                  color: DefaultTextStyle.of(ctx).style.color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final startOrSwitch = key(
      active ? 'action-last' : 'action-first',
      label,
      choices.isEmpty ? null : pick,
      primary: !active,
    );
    final stop = key('action-first', w.stopTimer, c.stopTimer, primary: true);
    return Column(
      key: const ValueKey('today-timer-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 16,
      children: [
        _shadowRoom(
          'timer-well',
          BrutalBlock(
            lead: true,
            color: wellColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                status,
                readout,
                Text(
                  active
                      ? w.text(task.title)
                      : saved == null
                      ? w.chooseTask
                      : w.text(saved.subject),
                  key: const ValueKey('today-timer-title'),
                  style: type.title.copyWith(color: ink),
                ),
                if (active)
                  Text(
                    '${_whole(c.projectName(task.project))}${w.dot}${w.since(timer.start)}',
                    style: type.secondary.copyWith(color: ink),
                  )
                else if (saved != null)
                  Text(
                    '${w.entrySaved}${w.dot}${c.personName(saved.person)}',
                    style: type.secondary.copyWith(color: ink),
                  ),
                if (!active && choices.isEmpty)
                  Text(
                    w.noTimerTasks,
                    style: type.secondary.copyWith(color: ink),
                  ),
                if (active)
                  StreamBuilder<DateTime>(
                    stream: c.ticks(const Duration(minutes: 1)),
                    initialData: c.repository.now(),
                    builder: (_, snapshot) {
                      final spent = c.estimateAt(snapshot.data!);
                      if (spent == null) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          const SizedBox(height: 4),
                          BrutalProgressBar(
                            value: (spent.spent / spent.estimate).clamp(0, 1),
                            color: ink,
                            semanticLabel: w.againstEstimate,
                          ),
                          Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.secondary.copyWith(color: ink),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        // Side by side while each key's words fit its half on one line.
        if (!active)
          startOrSwitch
        else
          StintPair(first: stop, second: startOrSwitch),
      ],
    );
  }

  // The square face paints its shadow outside its layout bounds. Count that
  // painted area when lining up the keys and figures with the flat chart.
  Widget _shadowRoom(String part, Widget child) {
    final offset = context.brutalTheme.shadow.offset;
    return Padding(
      key: ValueKey('today-$part'),
      padding: EdgeInsetsDirectional.only(end: offset.dx, bottom: offset.dy),
      child: child,
    );
  }

  Widget _raisedControl(
    String part,
    String name,
    VoidCallback? press, {
    required Widget child,
    bool signal = false,
  }) {
    final colors = context.brutalTheme.colors;
    final accent = _controlSignal(colors);
    return _shadowRoom(
      part,
      RawButton(
        onPressed: press,
        semanticLabel: name,
        excludeSemantics: true,
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final focus = states.contains(WidgetState.focused);
          final hover = states.contains(WidgetState.hovered);
          // When the action itself is orange, move the signal from the face
          // to the hard focus shadow so its shape stays visible. The face is
          // the signal itself under its own words (onSignal holds 4.5:1 on
          // it); the eased signal is the focus and hover shadow's colour only:
          // by night it lightened a green face under white words to 3.71:1.
          final signalFace = signal && !focus;
          return AnimatedBrutalSurface(
            decoration: BrutalSurfaceDecoration(
              fill: disabled
                  ? colors.surface
                  : signalFace
                  ? colors.signal
                  : colors.surface,
              foreground: disabled
                  ? colors.disabled
                  : signalFace
                  ? colors.onSignal
                  : colors.foreground,
              border: disabled ? colors.disabled : colors.foreground,
              shadow: disabled
                  ? const Color(0x00000000)
                  : focus
                  ? accent
                  : colors.foreground,
              travel: states.contains(WidgetState.pressed)
                  ? 1
                  : hover && !focus
                  ? .5
                  : 0,
            ),
            child: child,
          );
        },
      ),
    );
  }

  Widget _weekFigures(DateTime week) {
    final theme = context.brutalTheme, type = theme.textTheme;
    final data = c.dailyMinutes(week),
        peak = data.reduce((a, b) => a > b ? a : b);
    final ink = theme.colors.foreground;
    final days = [for (var i = 0; i < 7; i++) addDays(week, i)];
    Widget tile(String id, String label, String value, Place place) =>
        _raisedControl(
          'stat-$id',
          '$label, $value',
          () => go(place),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 4,
              children: [
                Text(label.toUpperCase(), style: type.caption),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  // One line when the pair measures the row, as when it is
                  // laid out: a wrapped measure left a taller tile.
                  child: Text(value, style: type.headline, softWrap: false),
                ),
              ],
            ),
          ),
        );
    return LayoutBuilder(
      builder: (ctx, room) {
        final short =
            room.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) < 260;
        final bars = Row(
          children: [
            for (final (i, day) in days.indexed)
              Expanded(
                child: BrutalTooltip(
                  message: '${w.weekday(day)}${w.dot}${w.duration(data[i])}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: .72,
                            heightFactor: data[i] == 0 ? null : data[i] / peak,
                            child: ColoredBox(
                              key: ValueKey('today-day-slot-$i'),
                              color: data[i] == 0
                                  ? ink.withValues(alpha: .4)
                                  : ink,
                              child: SizedBox(height: data[i] == 0 ? 2 : null),
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          short ? w.weekdayNarrow(day) : w.weekdayShort(day),
                          key: ValueKey('today-day-label-$i'),
                          style: type.caption.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
        final body = LayoutBuilder(
          builder: (ctx, area) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                peak == 0
                    ? w.noEntries
                    : '${w.logged.toUpperCase()}${w.dotInLine}${w.duration(0)}\u2060–\u2060${w.duration(peak)}',
                style: type.caption,
              ),
              if (area.hasBoundedHeight)
                Expanded(child: bars)
              else
                SizedBox(
                  height: 62 + MediaQuery.textScalerOf(ctx).scale(24),
                  child: bars,
                ),
            ],
          ),
        );
        final plot = Semantics(
          image: true,
          excludeSemantics: true,
          label: [
            w.logged,
            for (final (i, day) in days.indexed)
              '${w.weekday(day)} ${w.duration(data[i])}',
          ].join(', '),
          child: BrutalBlock(
            key: const ValueKey('today-chart'),
            // The tiles' inset, so the title starts on their captions' line.
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: body,
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            if (room.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) < 210)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  tile(
                    'tasks',
                    w.openTasks,
                    w.number(c.openTasks.length),
                    Place.tasks,
                  ),
                  tile(
                    'hours',
                    w.hoursThisWeek,
                    w.duration(c.totalMinutes(week)),
                    Place.time,
                  ),
                ],
              )
            else
              _BrutalPair(
                first: tile(
                  'tasks',
                  w.openTasks,
                  w.number(c.openTasks.length),
                  Place.tasks,
                ),
                second: tile(
                  'hours',
                  w.hoursThisWeek,
                  w.duration(c.totalMinutes(week)),
                  Place.time,
                ),
                gap: 8,
              ),
            if (room.hasBoundedHeight) Expanded(child: plot) else plot,
          ],
        );
      },
    );
  }
}

/// Measure each face at its own width, then give both the height of this row.
class _BrutalPair extends StatelessWidget {
  const _BrutalPair({
    required this.first,
    required this.second,
    required this.gap,
  });
  final Widget first, second;
  final double gap;
  @override
  Widget build(BuildContext context) => Table(
    columnWidths: {1: FixedColumnWidth(gap)},
    defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
    children: [
      TableRow(children: [first, const SizedBox.shrink(), second]),
    ],
  );
}

/// A short name or time kept on one line: a meta line breaks at the dots
/// between its phrases, never inside "Field guide" or "15m ago".
String _whole(String phrase) => phrase.replaceAll(' ', '\u00a0');
