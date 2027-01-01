part of '../stint_cyberdeck.dart';

extension _Today on _WorkspaceState {
  /// The deck: what needs Maya breaks in over the net, where her own wire is the
  /// timer; her plan and her week lie beside it.
  Widget today() {
    final acts = [
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      if (!wide) ...[
        if (phone)
          Builder(
            builder: (anchor) => _Tool(
              LucideIcons.plus,
              label: w.startNew,
              onPressed: () => startNew(anchor),
            ),
          ),
        // The bar has no place for Settings.
        _Tool(
          LucideIcons.settings2,
          label: w.settings,
          onPressed: () => go(Place.settings),
        ),
      ],
    ];
    final both =
        wide && _width >= _WorkspaceState._twoColumns && !largeText(context);
    return Builder(
      builder: (context) => _Page(
        title: w.greeting,
        acts: acts,
        body: WhenReady(
          this,
          builder: (_) {
            // It breaks in: heard first, wherever it stands.
            final needs = Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(1),
              child: NeedsYou(spot: needsSpot),
            );
            final deck = Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(2),
              child: KeyedSubtree(key: timerSpot, child: const _Deck()),
            );
            final plan = Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(3),
              child: KeyedSubtree(key: planSpot, child: const _Plan()),
            );
            Widget column(List<Widget> parts) => StintGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: parts,
              ),
            );
            const week = _Week();
            return both
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Expanded(flex: 8, child: column([deck, plan])),
                      Expanded(flex: 5, child: column([needs, week])),
                    ],
                  )
                : column([deck, const SizedBox(height: 14), needs, plan, week]);
          },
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

/// Maya's timer over the net it plugs her into.
class _Deck extends StatelessWidget {
  const _Deck();

  @override
  Widget build(BuildContext context) => CyberdeckCard(
    child: _On(
      _Ground.card,
      child: LayoutBuilder(
        builder: (context, box) {
          final beside = box.maxWidth >= 520 && !largeText(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (beside)
                const Row(
                  spacing: 24,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [_Elapsed(), _TimerTask()],
                      ),
                    ),
                    _TimerKeys(wide: false),
                  ],
                )
              else ...const [
                _Elapsed(),
                _TimerTask(),
                SizedBox(height: 14),
                _TimerKeys(wide: true),
              ],
              const SizedBox(height: 16),
              const CyberdeckDivider(),
              const SizedBox(height: 12),
              const _NetHead(),
              const SizedBox(height: 6),
              largeText(context) ? const _NetList() : _Net(wide: beside),
            ],
          );
        },
      ),
    ),
  );
}

/// What the net is, and how many are on it.
class _NetHead extends StatelessWidget {
  const _NetHead();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words;
    final type = context.look.textTheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              context.capitals(w.atWorkNow),
              semanticsLabel: w.atWorkNow,
              style: type.caption,
            ),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            w.number(crew.atWork.length),
            style: context.kit.text(context).small,
          ),
        ),
      ],
    );
  }
}

/// The net where large text leaves no room for its wires: a row each.
class _NetList extends StatelessWidget {
  const _NetList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final now in crew.atWork)
          if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
              case final task?)
            SaysHowFar(
              task.id,
              builder: (context) => kit.row(
                context,
                leading: kit.face(context, now.who),
                title: w.text(task.title),
                facts: [
                  crew.shortName(now.who),
                  c.projectName(task.project),
                  if (now.of case final of?) w.countOf(now.done!, of),
                ].join(w.dot),
                onPressed: () => context.host.open(task),
              ),
            ),
      ],
    );
  }
}

/// How long the timer has run.
class _Elapsed extends StatelessWidget {
  const _Elapsed();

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
        return Semantics(
          container: true,
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              // Its digits read left to right in every language.
              textDirection: TextDirection.ltr,
              maxLines: 1,
              style: figure.copyWith(
                fontSize: 64,
                height: 1.12,
                color: !active
                    ? context.colors.textFaint
                    : context.isDark
                    ? context.lit
                    : null,
              ),
            ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.heading,
        ),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => Text(
                w.spentOfEstimate(spent, estimate),
                style: type.secondary.copyWith(
                  color: spent > estimate ? context.colors.warning : null,
                ),
              ),
              null => const SizedBox.shrink(),
            },
          )
        else if (shown != null)
          Text(c.projectName(shown.project), style: type.secondary),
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

    void pick() => showCyberdeckCommandPalette(
      context: context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          RawCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            leading: _ProjectTile(task.project, size: 24),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final other = CyberdeckButton(
      onPressed: choices.isEmpty ? null : pick,
      style: wide ? _CyberKit._close : null,
      child: Text(w.switchTask),
    );
    final main = CyberdeckButton.primary(
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      style: wide ? _CyberKit._close : null,
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    return wide
        ? StintPair(spacing: 10, runSpacing: 10, first: other, second: main)
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [other, main],
          );
  }
}

/// The week so far: what it comes to and its days.
class _Week extends StatelessWidget {
  const _Week();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final text = context.kit.text(context);
    final week = mondayOf(studyToday), total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return _Section(
      title: w.hoursThisWeek,
      child: CyberdeckCard(
        onTap: () => host.showThisWeek(),
        semanticLabel: [
          w.ofTarget(total, target),
          w.hoursThisWeek,
        ].join(w.listSeparator),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Text(w.duration(total), style: text.title),
                  Text(w.toTarget(total, target), style: text.quiet),
                ],
              ),
              CyberdeckProgressBar(
                value: math.min(1, total / math.max(1, target)),
              ),
            ],
          ),
        ),
      ),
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
    // The grip's dots begin on the card's edge, 5 inside their picture.
    final slot = math.max(18.0, RawTapTargets.of(context).sizeOn().width);
    final before = math.max(0.0, 16 - (slot - 18) / 2 - 5);
    return _Section(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: CyberdeckDataFrame(
        children: [
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                w.noTasksToday,
                style: context.kit.text(context).quiet,
              ),
            )
          else
            // Tab walks the whole list before what is under it.
            StintGroup(
              child: StintGripList(
                builder: (row) => CyberdeckReorderableList<Task>(
                  style: CyberdeckStyle(
                    padding: WidgetStatePropertyAll(
                      EdgeInsetsDirectional.fromSTEB(before, 4, 0, 4),
                    ),
                  ),
                  items: tasks,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task, _) =>
                      row((beside) => _PlanRow(task, beside: beside)),
                ),
              ),
            ),
        ],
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
    // The row lights under its grip too, and over the list's own padding and
    // the rule under it.
    return StintRow(
      reach: EdgeInsetsDirectional.fromSTEB(beside, 4, 0, 5),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: CyberdeckListTile(
            showRule: false,
            onTap: () => c.changeTasks([task.id], done: !task.done),
            style: CyberdeckStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(beside - 10, 10, 16, 10),
              ),
            ),
            leading: ExcludeSemantics(
              child: CyberdeckCheckIndicator(
                value: task.done,
                states: const {},
              ),
            ),
            title: Text(
              w.text(task.title),
              style: text.row.copyWith(
                color: task.done ? text.faint : null,
                decoration: task.done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              [
                c.projectName(task.project),
                if (running) w.runningTimer,
              ].join(w.dot),
            ),
          ),
        ),
      ),
    );
  }
}
