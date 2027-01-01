part of '../stint_brutal.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya on the page's one colour, and beside it her timer and
  /// her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      topBar: _barOf(
        context,
        title: w.greeting,
        facts: [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
        acts: [
          if (searchAct case final search?)
            KeyedSubtree(key: commandSpot, child: search),
          if (!beside) _startNew,
          // A phone's row of places has none for Settings.
          if (phone)
            kit.signButton(
              context,
              StudioSign.settings,
              w.settings,
              () => go(Place.settings),
            ),
        ],
      ),
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 780;
            // Together the questions are higher than the window: the tour points
            // at the first.
            final needs = NeedsYou(spot: needsSpot);
            final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> cells) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: kit.cut ? BrutalSpacing.large : 0,
              children: cells,
            );
            return wide
                ? _Beside(
                    column([needs, const AtWorkNow()]),
                    column([timer, plan]),
                    shares: (7, 5),
                  )
                : column([timer, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// Maya's timer: its cell is in ink while the time runs, and paper again when
/// it is stopped.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final running =
        context.crew.c.data.timer != null && context.host.timer.task != null;
    return _Cell(
      ground: running ? _Ground.ink : _Ground.paper,
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final host = context.host, text = context.kit.text(context);
    final t = context.brutalTheme.textTheme;
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showBrutalCommandPalette(
      context.desk.context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          BrutalCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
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
        // As wide as its cell, or as high as it may be.
        child: FittedBox(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: t.display.copyWith(
              fontSize: 80,
              height: .95,
              letterSpacing: -4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(active ? w.runningTimer : w.stoppedTimer, style: text.name),
        const SizedBox(height: BrutalSpacing.medium),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 120),
          child: running == null
              ? clock(c.repository.now())
              : StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(seconds: 1)),
                  initialData: c.repository.now(),
                  builder: (_, now) => clock(now.data!),
                ),
        ),
        const SizedBox(height: BrutalSpacing.medium),
        if (shown == null)
          Text(w.noTimerTasks, style: text.quiet)
        else ...[
          Text(w.text(shown.title), style: t.title),
          const SizedBox(height: BrutalSpacing.tight),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => Text(
              [
                c.projectName(shown.project),
                if (active)
                  if (c.estimateAt(now.data!) case final spent?)
                    w.spentOfEstimate(spent.spent, spent.estimate)
                  else
                    w.since(running.start),
              ].join(w.dot),
              style: text.quiet,
            ),
          ),
        ],
        const SizedBox(height: BrutalSpacing.regular),
        StintPair(
          spacing: _apart(context),
          first: BrutalButton(
            icon: active
                ? const _StopSign()
                : const Icon(LucideIcons.play, size: 18),
            onPressed: active
                ? c.stopTimer
                : next == null
                ? null
                : () => c.track(next.id),
            child: Text(active ? w.stopTimer : w.startTimer),
          ),
          second: BrutalButton(
            onPressed: choices.isEmpty ? null : pick,
            child: Text(w.switchTask),
          ),
        ),
      ],
    );
  }
}

/// Stop, as on every player: a square, filled.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 13,
    child: ColoredBox(
      color: IconTheme.of(context).color ?? const Color(0xFF000000),
    ),
  );
}

/// The day's plan in Maya's order. A press anywhere on a row ticks it; its grip
/// moves it, or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, c = context.crew.c, w = c.words;
    final tasks = c.todayTasks;
    final heading = _Heading(
      w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
    );
    if (tasks.isEmpty) {
      return _Cell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.small,
          children: [
            heading,
            Text(w.noTasksToday, style: kit.text(context).quiet),
          ],
        ),
      );
    }
    return kit._titled(
      context,
      heading,
      // Tab walks the whole list before what is under it.
      StintGroup(
        child: RawReorderableList<Task>(
          items: tasks,
          keyOf: (task) => task.id,
          labelOf: (task) => w.text(task.title),
          onReorder: c.movePlan,
          shrinkWrap: true,
          proxyDecorator: (child, _, _) => _Held(child: child),
          itemBuilder: (context, task, place) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (place.index > 0) const BrutalRule(),
              StintRow(
                row: _PlanRow(task),
                control: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: math.max(0, kit.room(context).left - 14),
                  ),
                  child: place.buildHandle(
                    (context, states, _) => MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          LucideIcons.gripVertical,
                          size: 20,
                          color: states.contains(WidgetState.focused)
                              ? context.brutalTheme.focusColor
                              : context.brutalTheme.colors.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row in the hand: a piece of paper with a shadow.
class _Held extends StatelessWidget {
  const _Held({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme;
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: theme.colors.surface,
        border: theme.ruleColor,
        foreground: theme.colors.foreground,
        shadow: theme.shadowColor,
      ),
      child: child,
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    final side = context.sheet.room(context).left;
    return _PressCell(
      key: ValueKey('plan-${task.id}'),
      checked: task.done,
      label: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      onPressed: () => c.changeTasks([task.id], done: !task.done),
      child: Builder(
        builder: (context) {
          final text = context.kit.text(context);
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(side, 10, 0, 10),
              child: Row(
                spacing: BrutalSpacing.medium,
                children: [
                  _Box(checked: task.done),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: BrutalSpacing.tight,
                      children: [
                        Text(
                          w.text(task.title),
                          style: text.row.copyWith(
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                            decorationThickness: 2,
                          ),
                        ),
                        Text(
                          [
                            c.projectName(task.project),
                            if (running) w.runningTimer,
                          ].join(w.dot),
                          style: running && !task.done
                              ? text.reading.copyWith(
                                  fontWeight: FontWeight.w700,
                                )
                              : text.quiet,
                        ),
                      ],
                    ),
                  ),
                  const StintRowSpace(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The box of a row that is ticked: the look's checkbox, which leaves the press
/// to the row.
class _Box extends StatelessWidget {
  const _Box({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeFocus(
      // It begins where a face does, and the words after it as after a face.
      child: SizedBox(
        width: 36,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: BrutalTheme(
            data: context.brutalTheme.copyWith(
              tapTargets: const RawTapTargets(
                touch: Size.zero,
                pointer: Size.zero,
              ),
            ),
            child: BrutalCheckbox(value: checked, onChanged: (_) {}),
          ),
        ),
      ),
    ),
  );
}
