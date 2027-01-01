part of '../stint_we_design.dart';

extension _Today on _WorkspaceState {
  Widget today() {
    final phone = context.isPhone;
    final date = [w.weekday(studyToday), w.shortDate(studyToday)];
    return _Page(
      bar: _barOf(
        context,
        title: w.today,
        acts: [
          if (searchAct case final search?)
            KeyedSubtree(key: commandSpot, child: search),
          Builder(
            builder: (anchor) => kit.signButton(
              context,
              StudioSign.add,
              w.startNew,
              () => startNew(anchor),
            ),
          ),
        ],
      ),
      head: _Head(title: w.greeting, facts: Facts([w.today, ...date])),
      footer: phone && c.state == DataState.ready
          ? KeyedSubtree(key: timerSpot, child: const _TimerBar())
          : null,
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            // Together the questions are higher than the window: the tour points
            // at the first.
            final needs = _OnGrey(child: NeedsYou(spot: needsSpot));
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            const atWork = _InList(child: AtWorkNow());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: children,
            );
            if (phone) {
              return column([
                _Group(
                  children: [
                    WeListTile(
                      leading: const _Face('maya', size: 56),
                      title: Text(w.greeting, style: context.type.title),
                      subtitle: Text(
                        date.join(w.dot),
                        style: context.type.secondary,
                      ),
                      showChevron: true,
                      semanticLabel: '${w.greeting}, ${w.settings}',
                      onTap: () => go(Place.settings),
                    ),
                  ],
                ),
                needs,
                plan,
                atWork,
              ]);
            }
            final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
            return wide
                ? kit.beside(
                    column([needs, atWork]),
                    column([timer, plan]),
                    shares: (7, 5),
                  )
                : column([needs, timer, plan, atWork]);
          },
        ),
      ),
    );
  }
}

/// The time on the task that runs, second by second.
class _Elapsed extends StatelessWidget {
  const _Elapsed(this.style);

  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, running = c.data.timer;
    Widget clock(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: Text(
          value,
          textDirection: TextDirection.ltr,
          maxLines: 1,
          style: style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
            color: running == null ? context.colors.inkMuted : null,
          ),
        ),
      );
    }

    return running == null
        ? clock(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => clock(now.data!),
          );
  }
}

/// How much of the estimate the running timer has used.
class _Spent extends StatelessWidget {
  const _Spent({this.hasBar = false});

  final bool hasBar;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(minutes: 1)),
      initialData: c.repository.now(),
      builder: (context, now) => switch (c.estimateAt(now.data!)) {
        (:final spent, :final estimate)? when hasBar => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            WeProgressBar(
              value: estimate == 0 ? 1 : (spent / estimate).clamp(0.0, 1.0),
              semanticLabel: w.estimateHeading,
              style: spent > estimate
                  ? WeStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        context.colors.danger,
                      ),
                    )
                  : null,
            ),
            Facts([w.spentOfEstimate(spent, estimate)]),
          ],
        ),
        (:final spent, :final estimate)? => Facts([
          w.spentOfEstimate(spent, estimate),
        ]),
        null => const SizedBox.shrink(),
      },
    );
  }
}

/// Another task for the timer, from the tasks that are open.
void _pickTask(BuildContext context) {
  final host = context.host, c = context.crew.c, w = c.words;
  final active = c.data.timer != null;
  showWeCommandPalette(
    context,
    hintText: w.search,
    commands: [
      for (final task in host.timer.choices)
        WeCommand(
          label: w.text(task.title),
          group: c.projectName(task.project),
          onPressed: () => active ? c.track(task.id) : host.queue(task.id),
        ),
    ],
  );
}

/// The timer at a phone's foot: the task under the thumb, and the green button
/// that starts and stops it.
class _TimerBar extends StatelessWidget {
  const _TimerBar();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final (:task, :choices, :next) = context.host.timer;
    final active = c.data.timer != null && task != null;
    final shown = active ? task : next;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.type.body,
        ),
        if (shown != null)
          _ClockLine(active ? null : c.projectName(shown.project)),
      ],
    );
    return Row(
      spacing: 10,
      children: [
        if (shown != null)
          ExcludeSemantics(child: kit.projectMark(context, shown.project)),
        Expanded(
          child: choices.isEmpty
              ? words
              : Stack(
                  children: [
                    MergeSemantics(child: words),
                    // What runs is read by itself, before the way to another.
                    Positioned.fill(
                      child: RawButton(
                        onPressed: () => _pickTask(context),
                        semanticLabel: w.switchTask,
                        builder: (context, states, _) => WeSurface(
                          face: WeFace(
                            veil: states.contains(WidgetState.pressed)
                                ? context.colors.line
                                : null,
                            radius: context.look.corners.small,
                            focus: states.contains(WidgetState.focused),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        WeButton.primary(
          size: WeButtonSize.medium,
          // Beside the task it is no wider than its word needs.
          style: WeStyle(
            minimumSize: WidgetStatePropertyAll(
              Size(72, context.isDesktop ? 36 : 40),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
          onPressed: active
              ? c.stopTimer
              : next == null
              ? null
              : () => c.track(next.id),
          child: Text(active ? w.stopTimer : w.startTimer),
        ),
      ],
    );
  }
}

/// The clock and, after a dot, what is said of the task: [words], or how much of
/// its estimate is used. What has no room beside the clock is one line under it.
class _ClockLine extends StatelessWidget {
  const _ClockLine(this.words);

  final String? words;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, style = context.type.secondary;
    double wide(String text, [TextStyle? own]) =>
        widthOfAll(context, [TextSpan(text: text)], own ?? style);
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(minutes: 1)),
      initialData: c.repository.now(),
      builder: (context, now) {
        final said = switch (c.estimateAt(now.data!)) {
          _ when words != null => words!,
          (:final spent, :final estimate)? => w.spentOfEstimate(
            spent,
            estimate,
          ),
          null => '',
        };
        final clock = _Elapsed(style);
        if (said.isEmpty) return clock;
        final line = Text(said, maxLines: 1, softWrap: false, style: style);
        // Its digits are as wide as each other.
        final needs =
            wide(
              w.elapsed(Duration.zero),
              style.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ) +
            wide(w.dot) +
            wide(said) +
            1;
        return LayoutBuilder(
          builder: (context, box) => needs <= box.maxWidth
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    clock,
                    ExcludeSemantics(child: Text(w.dot, style: style)),
                    Flexible(child: line),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    clock,
                    FittedBox(fit: BoxFit.scaleDown, child: line),
                  ],
                ),
        );
      },
    );
  }
}

/// The timer on a wider page.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = context.host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;
    return _Block(
      title: active ? w.runningTimer : w.stoppedTimer,
      end: active ? Text(w.since(running.start)) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (shown != null)
            Row(
              spacing: 12,
              children: [
                kit.projectMark(context, shown.project),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.text(shown.title), style: text.name),
                      Facts([c.projectName(shown.project)]),
                    ],
                  ),
                ),
              ],
            )
          else
            Text(w.noTimerTasks, style: text.quiet),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: _Elapsed(context.type.figure),
          ),
          if (active) const _Spent(hasBar: true),
          kit.run([
            kit.button(
              context,
              active ? w.stopTimer : w.startTimer,
              active
                  ? c.stopTimer
                  : next == null
                  ? null
                  : () => c.track(next.id),
              act: StudioAct.main,
            ),
            kit.button(
              context,
              w.switchTask,
              choices.isEmpty ? null : () => _pickTask(context),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Today's tasks, to tick off and to put in another order.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Block(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      padding: tasks.isEmpty ? const EdgeInsets.all(_side) : EdgeInsets.zero,
      child: tasks.isEmpty
          ? Text(w.noTasksToday, style: context.type.body)
          // Tab walks the whole list before what is under it.
          : StintGroup(
              child: WeReorderableList<Task>(
                items: tasks,
                keyOf: (task) => task.id,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                itemBuilder: (_, task) => _PlanRow(task),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    return Padding(
      // As high as the other rows of two lines.
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: RawButton(
        key: ValueKey('plan-${task.id}'),
        role: RawButtonRole.checkbox,
        checked: task.done,
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        builder: (context, states, _) => WeSurface(
          face: WeFace(
            radius: context.look.corners.small,
            focus: states.contains(WidgetState.focused),
          ),
          // The tick on one line with the grip, in the middle of the row. The
          // words begin where those after a face do.
          child: Row(
            spacing: 28,
            children: [
              _Tick(on: task.done, over: states.contains(WidgetState.hovered)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}

/// The checkbox of a row that is itself what is pressed: its drawing alone,
/// from the row's edge on.
class _Tick extends StatelessWidget {
  const _Tick({required this.on, required this.over});

  final bool on, over;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: 24,
          child: OverflowBox(
            maxWidth: 44,
            maxHeight: 44,
            child: WeCheckbox(
              value: on,
              onChanged: (_) {},
              style: over
                  ? WeStyle(
                      sideColor: WidgetStatePropertyAll(
                        context.colors.inkMuted,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}
