part of '../stint_hyper_design.dart';

extension _Today on _WorkspaceState {
  /// A weather page: what runs is the large figure in the sky, and what the day
  /// holds lies on glass under it. In a wide window the plan, the week and who
  /// is at work stand beside them.
  Widget today() {
    final acts = [
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      if (!beside) ...[
        if (!phone)
          Builder(
            builder: (anchor) => _Tool(
              HyperIcons.add,
              label: w.startNew,
              onPressed: () => startNew(anchor),
            ),
          ),
        // The bar has no place for Settings.
        _Tool(
          HyperIcons.settingsOutline,
          label: w.settings,
          onPressed: () => go(Place.settings),
        ),
      ],
    ];
    final both = wide && !largeText(context);
    return _InTheSky(
      child: Builder(
        builder: (context) => _Page(
          title: w.greeting,
          acts: acts,
          body: WhenReady(
            this,
            builder: (_) {
              Widget column(List<Widget> parts) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: parts,
              );
              final now = KeyedSubtree(
                key: timerSpot,
                child: _Now(large: both),
              );
              final needs = NeedsYou(spot: needsSpot);
              final plan = KeyedSubtree(key: planSpot, child: const _Plan());
              // One is heard after the other, and gone through with Tab.
              Widget half(int at, int flex, List<Widget> parts) => Expanded(
                flex: flex,
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  sortKey: OrdinalSortKey(at.toDouble()),
                  child: StintGroup(child: column(parts)),
                ),
              );
              return both
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20,
                      children: [
                        half(1, 6, [now, needs]),
                        half(2, 5, [plan, const _Week(), const _AtWork()]),
                      ],
                    )
                  : column([now, needs, plan, const _Week(), const _AtWork()]);
            },
          ),
        ),
      ),
    );
  }
}

/// Today, whose sky the app has behind everything. As another page comes in over
/// it, the app has that page's look already, and Today goes on standing as it did,
/// in a sky of its own.
class _InTheSky extends StatefulWidget {
  const _InTheSky({required this.child});

  final Widget child;

  @override
  State<_InTheSky> createState() => _InTheSkyState();
}

class _InTheSkyState extends State<_InTheSky> {
  // The page keeps where it was scrolled to.
  final _page = GlobalKey();
  MediaQueryData? _room;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, look = HyperTheme.of(context);
    final room = MediaQuery.of(context);
    final page = KeyedSubtree(key: _page, child: widget.child);
    if (c.place == Place.today) {
      _room = room;
      return page;
    }
    return HyperTheme(
      data: _onSky(look),
      child: MediaQuery(
        data: _room ?? room,
        child: HyperScene(
          backdrop: _skyOf(look, c.settings.accent),
          child: page,
        ),
      ),
    );
  }
}

/// Builds with the studio's clock, each second while Maya's timer runs.
class _Ticks extends StatelessWidget {
  const _Ticks({required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    if (c.data.timer == null) return builder(c.repository.now());
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(seconds: 1)),
      initialData: c.repository.now(),
      builder: (_, now) => builder(now.data!),
    );
  }
}

/// What runs, right on the sky: the figure, what it stands for and the timer's
/// two buttons.
class _Now extends StatelessWidget {
  const _Now({required this.large});

  /// Whether it stands in half of a wide window.
  final bool large;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, large ? 40 : 30, 16, large ? 26 : 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Elapsed(size: large ? 124 : 92),
        const SizedBox(height: 4),
        const _TimerTask(),
        SizedBox(height: large ? 24 : 20),
        _TimerKeys(wide: !large),
      ],
    ),
  );
}

/// How long the timer has run, in the thin figures of HyperOS's clock and
/// weather.
class _Elapsed extends StatelessWidget {
  const _Elapsed({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, timer = c.data.timer;
    final active = timer != null && context.host.timer.task != null;
    return _Ticks(
      builder: (now) {
        final value = w.elapsed(
          active ? now.difference(timer.start) : Duration.zero,
        );
        final figure = context.look.textTheme.figure;
        final digits = Text(
          value,
          // Its digits read left to right in every language.
          textDirection: TextDirection.ltr,
          maxLines: 1,
          style: figure.copyWith(
            fontSize: size,
            height: 1.08,
            color: active ? null : context.colors.inkMuted,
          ),
        );
        return Semantics(
          container: true,
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            // On the sky it thins out downwards, as the weather's degrees do.
            child: context.colors.isScene
                ? ShaderMask(
                    shaderCallback: (box) => const RawLinearGradient(
                      begin: Alignment(0, -.2),
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xB3FFFFFF)],
                    ).createShader(box),
                    child: digits,
                  )
                : digits,
          ),
        );
      },
    );
  }
}

/// What the timer runs on and how that stands against the estimate; stopped,
/// the task it would start.
class _TimerTask extends StatelessWidget {
  const _TimerTask();

  @override
  Widget build(BuildContext context) {
    final type = context.look.textTheme, c = context.crew.c, w = c.words;
    final (:task, choices: _, :next) = context.host.timer;
    final active = c.data.timer != null && task != null;
    final shown = active ? task : next;
    final quiet = type.reading.copyWith(color: context.colors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.title,
        ),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => Text(
                w.spentOfEstimate(spent, estimate),
                style: quiet.copyWith(
                  color: spent > estimate ? context.colors.warning : null,
                ),
              ),
              null => const SizedBox.shrink(),
            },
          )
        else if (shown != null)
          Text(c.projectName(shown.project), style: quiet),
      ],
    );
  }
}

/// The timer's two buttons.
class _TimerKeys extends StatelessWidget {
  const _TimerKeys({required this.wide});

  /// Whether they share the whole line.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final (:task, :choices, :next) = host.timer;
    final active = c.data.timer != null && task != null;

    void pick() => showHyperCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          HyperCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            icon: _ProjectTile(task.project, size: 24),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final kit = context.kit;
    final other = kit.button(
      context,
      w.switchTask,
      choices.isEmpty ? null : pick,
    );
    final main = kit.button(
      context,
      active ? w.stopTimer : w.startTimer,
      active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      act: StudioAct.main,
    );
    return wide
        ? StintPair(spacing: 12, runSpacing: 10, first: other, second: main)
        : Wrap(spacing: 12, runSpacing: 10, children: [other, main]);
  }
}

/// The week as a weather page has its days: on each line when the work began,
/// how long it went on and when it ended, and what it came to.
class _Week extends StatelessWidget {
  const _Week();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final type = context.look.textTheme, text = context.kit.text(context);
    final week = mondayOf(studyToday), total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    final hours = _HoursOf(c, week);
    // The days to come are empty still.
    final days = [
      for (var i = 0; i < 7; i++)
        if (addDays(week, i) case final day
            when !day.isAfter(studyToday) || hours.on(day).isNotEmpty)
          day,
    ];
    return HyperCard(
      onTap: () => host.showThisWeek(),
      semanticLabel: [
        w.ofTarget(total, target),
        w.hoursThisWeek,
      ].join(w.listSeparator),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(w.hoursThisWeek, style: text.heading),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(w.duration(total), style: type.headline),
                Text(w.toTarget(total, target), style: text.quiet),
              ],
            ),
            const SizedBox(height: 8),
            for (final (i, day) in days.indexed) ...[
              if (i > 0) const HyperDivider(),
              _DayLine(day, hours: hours),
            ],
          ],
        ),
      ),
    );
  }
}

/// A day of the week's card.
class _DayLine extends StatelessWidget {
  const _DayLine(this.day, {required this.hours});

  final DateTime day;
  final _HoursOf hours;

  @override
  Widget build(BuildContext context) {
    final w = context.words, text = context.kit.text(context);
    final type = context.look.textTheme, large = largeText(context);
    final entries = hours.on(day), minutes = hours.minutesOn(day);
    final now = day == studyToday;
    final name = type.body.copyWith(
      fontSize: type.reading.fontSize,
      height: 22 / 16,
      fontWeight: now ? type.bodyStrong.fontWeight : null,
      fontVariations: now ? type.bodyStrong.fontVariations : null,
    );
    String nameOf(DateTime day) => day == studyToday ? w.today : w.weekday(day);
    double widest(Iterable<String> words, TextStyle style) =>
        [for (final word in words) textWidth(context, word, style)]
            .reduce(math.max)
            .ceilToDouble();
    Widget end(String words, TextStyle style, double width) => SizedBox(
      width: width,
      child: Text(words, style: style, textAlign: TextAlign.end, maxLines: 1),
    );
    final clock = widest([w.clock(20 * 60)], text.small);
    final total = Text(
      w.duration(minutes),
      style: name.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
    final bar = _DayBar(entries, hours: hours);
    final first =
        12 +
        widest([
          for (var i = 0; i < 7; i++) nameOf(addDays(hours.week, i)),
        ], name.copyWith(fontWeight: FontWeight.w700));
    final last = 14 + widest([w.duration(9 * 60 + 45)], name);
    if (large) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(child: Text(nameOf(day), style: name)),
                total,
              ],
            ),
            bar,
          ],
        ),
      );
    }
    return SizedBox(
      height: 42,
      child: LayoutBuilder(
        builder: (context, box) {
          // Where it is narrow the bar says alone when it was.
          final hour = clock + 10;
          final told =
              entries.isNotEmpty &&
              box.maxWidth - first - last - 2 * hour >= 56;
          return Row(
            children: [
              SizedBox(
                width: math.min(first, box.maxWidth / 2),
                child: Text(nameOf(day), maxLines: 1, style: name),
              ),
              if (told) ...[
                end(w.clock(entries.first.start), text.small, clock),
                const SizedBox(width: 10),
              ],
              Expanded(child: bar),
              if (told) ...[
                const SizedBox(width: 10),
                end(w.clock(entries.last.end), text.small, clock),
              ],
              SizedBox(
                width: math.min(last, box.maxWidth / 2),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: total,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Everybody at work, people and agents in one group.
class _AtWork extends StatelessWidget {
  const _AtWork();

  /// How long [now] has gone on.
  static Widget since(BuildContext context, AtWork now) {
    final crew = context.crew, w = crew.c.words;
    return ValueListenableBuilder(
      valueListenable: crew.seconds,
      builder: (context, _, _) => Text(
        w.duration(math.max(1, crew.now.difference(now.since).inMinutes)),
        style: context.kit.text(context).small,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    return kit.list(
      context,
      title: w.atWorkNow,
      rows: [
        for (final now in crew.atWork)
          if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
              case final task?)
            SaysHowFar(
              task.id,
              builder: (context) => kit.atWork(
                context,
                who: now.who,
                title: w.text(task.title),
                facts: [
                  crew.shortName(now.who),
                  c.projectName(task.project),
                  if (now.of case final of?) w.countOf(now.done!, of),
                ].join(w.dot),
                time: since(context, now),
                onPressed: () => context.host.open(task),
              ),
            ),
      ],
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off, its grip moves it,
/// or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Section(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? HyperCard(
              child: Text(
                w.noTasksToday,
                style: context.kit.text(context).quiet,
              ),
            )
          : HyperCard(
              style: const HyperStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 4),
                ),
              ),
              // Tab walks the whole list before what is under it.
              child: StintGroup(
                child: StintGripList(
                  builder: (row) => HyperReorderableList<Task>(
                    items: tasks,
                    // The grips end where a question's sign does.
                    style: const HyperStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsetsDirectional.fromSTEB(16, 6, 0, 6),
                      ),
                    ),
                    keyOf: (task) => task.id,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) =>
                        row((beside) => _PlanRow(task, beside: beside)),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// What the list keeps beside the row: its grip and its own padding.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    final reach = EdgeInsetsDirectional.fromSTEB(12, 7, beside - 20, 7);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      // It lights from edge to edge, under its grip too.
      child: StintRow(
        reach: reach,
        row: RawButton(
          key: ValueKey('plan-${task.id}'),
          role: RawButtonRole.checkbox,
          checked: task.done,
          onPressed: () => c.changeTasks([task.id], done: !task.done),
          builder: (context, states, _) => HyperSurface(
            states: states,
            face: HyperFace(
              fill: context.colors.ink.withValues(alpha: 0),
              radius: 12,
              line: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            // The tick is a picture: the row is what is pressed.
            child: Padding(
              padding: reach,
              child: Row(
                spacing: 26,
                children: [
                  // Its own room for a finger is the row's here.
                  SizedBox.square(
                    dimension: 26,
                    child: OverflowBox(
                      maxWidth: 56,
                      maxHeight: 56,
                      child: ExcludeFocus(
                        child: IgnorePointer(
                          child: ExcludeSemantics(
                            child: HyperCheckbox(
                              value: task.done,
                              onChanged: (_) {},
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          w.text(task.title),
                          style: text.row.copyWith(
                            color: task.done ? text.faint : null,
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Facts([
                          c.projectName(task.project),
                          if (running) w.runningTimer,
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
