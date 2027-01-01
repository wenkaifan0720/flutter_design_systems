part of '../stint_ant_design.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya, a card for each, and who is at work; beside them her
  /// own day, the timer and the plan.
  Widget today() {
    final phone = context.isPhone;
    final date = Facts([
      if (!phone) w.today,
      w.weekday(studyToday),
      w.shortDate(studyToday),
    ]);
    return _Page(
      bar: _barOf(
        context,
        title: w.today,
        acts: [
          Builder(
            builder: (anchor) => kit.signButton(
              context,
              StudioSign.add,
              w.startNew,
              () => startNew(anchor),
            ),
          ),
          // A phone's bar has no place for Settings.
          kit.signButton(
            context,
            StudioSign.settings,
            w.settings,
            () => go(Place.settings),
          ),
        ],
      ),
      head: _Head(title: w.greeting, over: date),
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 840;
            // Together the questions are higher than the window: the tour points
            // at the first.
            final needs = _OnGrey(child: NeedsYou(spot: needsSpot));
            final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: phone ? 12 : 24,
              children: children,
            );
            if (wide) {
              return kit.beside(
                column([needs, const AtWorkNow()]),
                column([timer, plan]),
                shares: (7, 5),
              );
            }
            return column([
              if (phone) ...[
                _SearchField(key: commandSpot),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    date,
                    Semantics(
                      header: true,
                      child: Text(
                        w.greeting,
                        style: context.type.heading3.copyWith(fontSize: 22),
                      ),
                    ),
                  ],
                ),
              ],
              needs,
              timer,
              plan,
              const AtWorkNow(),
            ]);
          },
        ),
      ),
    );
  }
}

/// Maya's timer: how long it has run, on what, and how that stands against the
/// estimate. Stopped, it offers the task it would start.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next, phone = context.isPhone;

    void take(Task task) => active ? c.track(task.id) : host.queue(task.id);
    void pick() => showAntCommandPalette(
      context: context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          AntCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => take(task),
          ),
      ],
    );

    Widget clock(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: context.type.heading1.copyWith(
              fontSize: 38,
              fontWeight: FontWeight.w400,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: active ? null : text.faint,
            ),
          ),
        ),
      );
    }

    return _Card(
      title: active ? w.runningTimer : w.stoppedTimer,
      end: active ? Text(w.since(running.start)) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: phone ? 12 : 16,
        children: [
          if (running == null)
            clock(c.repository.now())
          else
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(seconds: 1)),
              initialData: c.repository.now(),
              builder: (_, now) => clock(now.data!),
            ),
          if (shown != null)
            Row(
              spacing: 12,
              children: [
                kit.projectMark(context, shown.project, small: true),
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
          if (active)
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(minutes: 1)),
              initialData: c.repository.now(),
              builder: (context, now) => switch (c.estimateAt(now.data!)) {
                (:final spent, :final estimate)? => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    AntProgress(
                      value: estimate == 0
                          ? 1
                          : (spent / estimate).clamp(0.0, 1.0),
                      status: spent > estimate
                          ? AntProgressStatus.exception
                          : AntProgressStatus.normal,
                      showInfo: false,
                      semanticLabel: w.estimateHeading,
                    ),
                    Facts([w.spentOfEstimate(spent, estimate)]),
                  ],
                ),
                null => const SizedBox.shrink(),
              },
            ),
          kit.run([
            AntButton(
              type: AntButtonType.primary,
              size: context.look.isMobile && phone
                  ? AntSize.small
                  : AntSize.middle,
              icon: AntIcon(
                active ? AntIcons.pauseOutlined : AntIcons.caretRightOutlined,
              ),
              onPressed: active
                  ? c.stopTimer
                  : next == null
                  ? null
                  : () => c.track(next.id),
              child: Text(active ? w.stopTimer : w.startTimer),
            ),
            AntButton(
              size: context.look.isMobile && phone
                  ? AntSize.small
                  : AntSize.middle,
              icon: const AntIcon(AntIcons.swapOutlined),
              onPressed: choices.isEmpty ? null : pick,
              child: Text(w.switchTask),
            ),
          ]),
        ],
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
    final text = context.kit.text(context);
    return _Card(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? Text(w.noTasksToday, style: text.body)
          // Tab walks the whole list before what is under it.
          : StintGroup(
              child: AntReorderableList<Task>(
                // Its grips stand where the card's words begin.
                style: const AntStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: AntCheckbox(
        key: ValueKey('plan-${task.id}'),
        value: task.done,
        onChanged: (_) => c.changeTasks([task.id], done: !task.done),
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.text(task.title),
              style: text.row.copyWith(
                color: task.done ? text.faint : null,
                decoration: task.done ? TextDecoration.lineThrough : null,
              ),
            ),
            Facts([c.projectName(task.project), if (running) w.runningTimer]),
          ],
        ),
      ),
    );
  }
}
