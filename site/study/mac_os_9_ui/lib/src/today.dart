part of '../stint_mac_os_9.dart';

/// Mac OS 9's own words in Stint's four languages.
extension _MacOs9Words on StintWords {
  String _own(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  String get question => _own('Question', 'السؤال', '问题', 'Pregunta');
  String get from => _own('From', 'من', '来自', 'De');
  String get received => _own('Received', 'وصل', '收到时间', 'Recibida');
  String get isNew => _own('New', 'جديد', '新', 'Nuevo');
  String get go => _own('Go', 'انتقال', '前往', 'Ir');
  String get timerMenu => _own('Timer', 'المؤقّت', '计时器', 'Cronómetro');
  String get zoom => _own('Zoom', 'تكبير', '缩放', 'Ampliar');
}

/// Where a question was asked: in a project's talk, or the agent's own.
Talk _talkOf(StintCrew crew, Need need) => switch (need) {
  CardNeed(:final talk) => talk,
  TaskNeed(:final task) => crew.roomOf(task.project),
};

extension _Today on _WorkspaceState {
  /// The day in one window: the timer, what waits for Maya as a list with the
  /// chosen question's words and answers under it, then her plan, and who is at
  /// what.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      facts: [
        w.greeting,
        [w.weekday(studyToday), w.shortDate(studyToday)].join(' '),
      ],
      acts: [
        // In the hand there is no menu bar.
        if (phone) ...[
          KeyedSubtree(key: commandSpot, child: searchAct!),
          Builder(
            builder: (anchor) => _IconAct(
              icon: MacOs9Icons.add,
              label: w.startNew,
              act: () => startNew(anchor),
              bare: true,
            ),
          ),
          _IconAct(
            icon: _Drawn.settings,
            label: w.settings,
            act: () => go(Place.settings),
            bare: true,
          ),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth / StintTextSize.of(context) >= 560;
            final clock = KeyedSubtree(key: timerSpot, child: const _Clock());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            const working = _Ground(_GroundOf.list, child: AtWorkNow());
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.px(12),
              children: [
                if (phone) KitText(w.greeting, style: kit.text(context).quiet),
                clock,
                _Waiting(spot: needsSpot, wide: wide),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: context.px(12),
                    children: [
                      Expanded(child: plan),
                      const Expanded(child: working),
                    ],
                  )
                else ...[
                  plan,
                  working,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The questions that wait for Maya, as mail was read: a list of them, and under
/// it the chosen one's words and its answers. The newest is chosen until she
/// picks another.
class _Waiting extends StatefulWidget {
  const _Waiting({required this.spot, required this.wide});

  /// Put on the list, or on the line that says there is nothing.
  final GlobalKey spot;
  final bool wide;

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting> {
  String? chosen;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, needs = crew.needs;
    final kit = context.kit;
    final open =
        needs.where((need) => need.id == chosen).firstOrNull ??
        needs.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(
          title: Text(w.needsYou),
          trailing: needs.isEmpty ? null : kit.count(context, needs.length),
        ),
        if (open == null)
          MacOs9List(
            key: widget.spot,
            children: [
              Padding(
                padding: EdgeInsets.all(context.px(8)),
                child: Settled(w.nothingNeedsYou),
              ),
            ],
          )
        else ...[
          KeyedSubtree(key: widget.spot, child: _list(context, needs, open)),
          SizedBox(height: context.px(8)),
          MacOs9GroupBox(child: _Question(open, key: ValueKey(open.id))),
        ],
      ],
    );
  }

  void _choose(Need need) => setState(() => chosen = need.id);

  Widget _list(BuildContext context, List<Need> needs, Need open) {
    final crew = context.crew, w = context.words;
    if (!widget.wide) {
      return MacOs9List(
        semanticLabel: w.needsYou,
        children: [
          for (final need in needs)
            MacOs9ListTile(
              leading: _Face(need.agent, size: 32, named: false),
              title: Text(askOf(w, need)),
              description: Text(
                [crew.shortName(need.agent), crew.stamp(need.at)].join(w.dot),
              ),
              isSelected: need == open,
              onPressed: () => _choose(need),
            ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) => MacOs9Table<Need>(
        semanticLabel: w.needsYou,
        columns: [
          MacOs9TableColumn(
            label: w.question,
            textOf: (need) => askOf(w, need),
            // What the others, the scroll bar and the frame leave it.
            width:
                ((box.maxWidth / context.px(1) - 20) /
                            _PlaceList._enlarged(context) -
                        290)
                    .floor()
                    .clamp(150, 300),
          ),
          MacOs9TableColumn(
            label: w.from,
            textOf: (need) => crew.shortName(need.agent),
            width: 70,
          ),
          MacOs9TableColumn(
            label: w.project,
            // A chat of two belongs to none.
            textOf: (need) => switch (_talkOf(crew, need)) {
              final talk when talk.isRoom => crew.titleOf(talk),
              _ => '',
            },
            width: 130,
          ),
          MacOs9TableColumn(
            label: w.received,
            textOf: (need) => crew.stamp(need.at),
            width: 90,
          ),
        ],
        rows: needs,
        selected: {open},
        onSelected: (chosen) {
          if (chosen.firstOrNull case final need?) _choose(need);
        },
        iconOf: (need) => _Face(need.agent, size: 16, named: false),
      ),
    );
  }
}

/// The chosen question: who asks and where, what, and all that is needed to
/// answer it.
class _Question extends StatelessWidget {
  const _Question(this.need, {super.key});

  final Need need;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, host = context.host;
    final talk = _talkOf(crew, need);
    return _Letter(
      who: need.agent,
      says: askOf(w, need),
      facts: [
        crew.shortName(need.agent),
        // A chat is called by the agent's own name.
        if (talk.isRoom) crew.titleOf(talk),
        crew.stamp(need.at),
      ],
      act: MacOs9Link(
        semanticLabel: w.openTheTalkIn(crew.titleOf(talk)),
        onPressed: () => switch (talk.project) {
          final project? => host.openRoom(project),
          null => host.openTalk(talk.id),
        },
        child: Text(w.openTheTalk),
      ),
      child: NeedBody(need),
    );
  }
}

/// How long Maya is at it, what it is, and the buttons that stop it and turn to
/// another task. Stopped, it shows the task it would start.
class _Clock extends StatelessWidget {
  const _Clock();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.look.textTheme, colors = context.look.colors;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    Widget reading(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: KitText(
          value,
          maxLines: 1,
          softWrap: false,
          style: t.heading.copyWith(
            color: active ? colors.text : colors.disabledText,
          ),
        ),
      );
    }

    final time = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
    final stop = MacOs9Button(
      icon: MacOs9Icon(active ? _Drawn.stop : MacOs9Icons.play),
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    final turn = MacOs9Button(
      onPressed: choices.isEmpty ? null : () => _switchTask(context),
      child: Text(w.switchTask),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.px(1),
      children: [
        KitText(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          style: t.body.copyWith(color: colors.text),
        ),
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (context, time) => KitText(
            [
              if (active) ...[
                c.projectName(task.project),
                if (c.estimateAt(time.data!) case final spent?)
                  w.spentOfEstimate(spent.spent, spent.estimate)
                else
                  w.since(running.start),
              ] else
                w.stoppedTimer,
            ].join(w.dot),
            style: t.caption.copyWith(color: colors.secondaryText),
          ),
        ),
      ],
    );
    return MacOs9GroupBox(
      label: Text(w.timerMenu),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth / StintTextSize.of(context) >= 560;
          // Large words leave no room for the time beside them.
          final under = box.maxWidth / StintTextSize.of(context) < 260;
          final first = Row(
            spacing: context.px(10),
            children: [
              const _Picture(_watch),
              Expanded(
                child: under
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: context.px(4),
                        children: [words, time],
                      )
                    : words,
              ),
              if (!under) time,
            ],
          );
          return wide
              ? Row(
                  spacing: context.px(12),
                  children: [
                    Expanded(child: first),
                    SizedBox(width: context.px(2)),
                    stop,
                    turn,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: context.px(10),
                  children: [
                    first,
                    StintPair(first: stop, second: turn),
                  ],
                );
        },
      ),
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off, its grip moves it,
/// or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Section(
      w.todaysPlan,
      ground: _GroundOf.none,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? MacOs9List(
              children: [
                Padding(
                  padding: EdgeInsets.all(context.px(8)),
                  child: KitText(
                    w.noTasksToday,
                    style: context.kit.text(context).body,
                  ),
                ),
              ],
            )
          : // Tab walks the whole list before what is under it.
            StintGroup(
              child: StintGripList(
                builder: (row) => MacOs9ReorderableListView<Task>(
                  items: tasks,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task) =>
                      row((beside) => _PlanRow(task, beside: beside)),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// The width the list keeps beside the row for its grip.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.look.textTheme, colors = context.look.colors;
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    return MacOs9Checkbox(
      key: ValueKey('plan-${task.id}'),
      value: task.done,
      onChanged: (_) => c.changeTasks([task.id], done: !task.done),
      semanticLabel: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KitText(
            w.text(task.title),
            style: t.list.copyWith(
              color: task.done ? colors.secondaryText : colors.text,
              decoration: task.done ? TextDecoration.lineThrough : null,
            ),
          ),
          KitText(
            [
              c.projectName(task.project),
              if (running) w.runningTimer,
            ].join(w.dot),
            style: t.caption.copyWith(color: colors.secondaryText),
          ),
        ],
      ),
    );
  }
}
