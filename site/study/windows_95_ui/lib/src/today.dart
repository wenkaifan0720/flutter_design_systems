part of '../stint_windows_95.dart';

/// The words of the menus and the tables in Stint's four languages.
extension _Win95Words on StintWords {
  String _own(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  // The letter after & opens the menu with Alt.
  String get fileMenu => _own('&File', 'ملف', '文件', '&Archivo');
  String get editMenu => _own('&Edit', 'تحرير', '编辑', '&Edición');
  String get viewMenu => _own('&View', 'عرض', '查看', '&Ver');
  String get timerMenu => _own('&Timer', 'المؤقّت', '计时器', '&Cronómetro');
  String get helpMenu => _own('&Help', 'تعليمات', '帮助', 'Ay&uda');
  String get startMenu => _own('Start', 'ابدأ', '开始', 'Inicio');
  String get minimize => _own('Minimize', 'تصغير', '最小化', 'Minimizar');
  String get maximize => _own('Maximize', 'تكبير', '最大化', 'Maximizar');
  String get restore => _own('Restore', 'استعادة', '还原', 'Restaurar');
  String get question => _own('Question', 'السؤال', '问题', 'Pregunta');
  String get from => _own('From', 'من', '来自', 'De');
  String get subject => _own('Subject', 'الموضوع', '主题', 'Asunto');
  String get who => _own('Who', 'مَن', '谁', 'Quién');
  String get received => _own('Received', 'وصل', '收到时间', 'Recibida');
  String get timerBox => timerMenu.replaceAll('&', '');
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
      heading: w.greeting,
      facts: [
        [w.weekday(studyToday), w.shortDate(studyToday)].join(' '),
      ],
      acts: [
        // In the hand there is no menu bar.
        if (phone) ...[
          KeyedSubtree(key: commandSpot, child: searchAct!),
          Builder(
            builder: (anchor) => _IconAct(
              icon: Win95Icons.add,
              label: w.startNew,
              act: () => startNew(anchor),
            ),
          ),
          _IconAct(
            icon: _Drawn.settings,
            label: w.settings,
            act: () => go(Place.settings),
          ),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final room = box.maxWidth / StintTextSize.of(context);
            final wide = room >= 560;
            final clock = KeyedSubtree(key: timerSpot, child: const _Clock());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            final working = wide
                ? const _Working()
                : const _Ground(_GroundOf.list, child: AtWorkNow());
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.px(12),
              children: [
                if (phone)
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: context.px(12),
                    children: [
                      Semantics(
                        header: true,
                        child: KitText(
                          w.greeting,
                          style: context.look.textTheme.title,
                        ),
                      ),
                      KitText(
                        [
                          w.weekday(studyToday),
                          w.shortDate(studyToday),
                        ].join(' '),
                        style: kit.text(context).quiet,
                      ),
                    ],
                  ),
                clock,
                _Waiting(spot: needsSpot, wide: wide),
                if (room >= 800)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: context.px(12),
                    children: [
                      Expanded(flex: 4, child: plan),
                      Expanded(flex: 5, child: working),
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

/// The questions that wait for Maya. On a desk they are read as mail was: a list of
/// them, and under it the chosen one's words and its answers. In the hand the chosen
/// one is a little window, with the others in a list under it. The newest is chosen
/// until she picks another.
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
    final open =
        needs.where((need) => need.id == chosen).firstOrNull ??
        needs.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          w.needsYou,
          end: needs.isEmpty ? null : context.kit.count(context, needs.length),
        ),
        if (open == null)
          Win95List(
            key: widget.spot,
            children: [
              Padding(
                padding: EdgeInsets.all(context.px(8)),
                child: Settled(w.nothingNeedsYou),
              ),
            ],
          )
        else if (widget.wide) ...[
          KeyedSubtree(key: widget.spot, child: _table(context, needs, open)),
          SizedBox(height: context.px(5)),
          _Mail(open, key: ValueKey(open.id)),
        ] else ...[
          KeyedSubtree(
            key: widget.spot,
            child: _Asks(open, key: ValueKey(open.id)),
          ),
          if (needs.length > 1) ...[
            SizedBox(height: context.px(8)),
            Win95List(
              semanticLabel: w.needsYou,
              children: [
                for (final need in needs)
                  if (need != open)
                    Win95ListTile(
                      leading: _Face(need.agent, size: 32, named: false),
                      title: Text(askOf(w, need)),
                      description: Text(
                        [
                          crew.shortName(need.agent),
                          crew.stamp(need.at),
                        ].join(w.dot),
                      ),
                      onPressed: () => _choose(need),
                    ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  void _choose(Need need) => setState(() => chosen = need.id);

  Widget _table(BuildContext context, List<Need> needs, Need open) {
    final crew = context.crew, w = context.words;
    return LayoutBuilder(
      builder: (context, box) =>
          _tableIn(context, box.maxWidth, needs, open, crew, w),
    );
  }

  Widget _tableIn(
    BuildContext context,
    double room,
    List<Need> needs,
    Need open,
    StintCrew crew,
    StintWords w,
  ) {
    final all = _columnOf(context, 80 + 120 + 80);
    // In large text the question has the room of the project.
    final holdsProject = _restOf(context, room, all) >= 200;
    return Win95Table<Need>(
      semanticLabel: w.needsYou,
      alwaysShowsSelection: true,
      columns: [
        Win95TableColumn(
          label: w.question,
          textOf: (need) => askOf(w, need),
          width: _restOf(
            context,
            room,
            holdsProject ? all : _columnOf(context, 80 + 80),
          ),
        ),
        Win95TableColumn(
          label: w.from,
          textOf: (need) => crew.shortName(need.agent),
          width: _columnOf(context, 80),
        ),
        if (holdsProject)
          Win95TableColumn(
            label: w.project,
            // A chat of two belongs to none.
            textOf: (need) => switch (_talkOf(crew, need)) {
              final talk when talk.isRoom => crew.titleOf(talk),
              _ => '',
            },
            width: _columnOf(context, 120),
          ),
        Win95TableColumn(
          label: w.received,
          textOf: (need) => crew.stamp(need.at),
          width: _columnOf(context, 80),
        ),
      ],
      rows: needs,
      selected: {open},
      onSelected: (chosen) {
        if (chosen.firstOrNull case final need?) _choose(need);
      },
      iconOf: (need) => _Face(need.agent, size: 16, named: false),
    );
  }
}

/// How many pixels a table [room] wide has left beside columns of [others].
int _restOf(BuildContext context, double room, int others) {
  final wide = ((room / context.px(1) + 1e-6).floor() - 4) ~/ _timesOf(context);
  return math.max(160, wide - others);
}

/// How many times as large a table's letters are drawn, for large text.
int _timesOf(BuildContext context) => math.max(
  1,
  context.grid.round(
    context.look.textTheme.body.fontSize! /
        (Win95Theme.isTouched(context) ? 15 : 11),
  ),
);

/// The width of a column with [words] in it, and at least [width].
int _columnFor(BuildContext context, int width, Iterable<String> words) => [
  _columnOf(context, width),
  for (final one in words)
    (widthOfAll(context, [TextSpan(text: one)], context.look.textTheme.body) /
                context.px(1) /
                _timesOf(context))
            .ceil() +
        14,
].reduce(math.max);

/// The width of a column: a finger's letters are wider.
int _columnOf(BuildContext context, int width) =>
    Win95Theme.isTouched(context) ? width * 4 ~/ 3 : width;

/// Everybody at work right now as a table, for a desk. A press opens what they are
/// at.
class _Working extends StatelessWidget {
  const _Working();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    Task? taskOf(AtWork now) =>
        c.data.tasks.where((task) => task.id == now.task).firstOrNull;
    String timeOf(AtWork now) =>
        w.duration(math.max(1, crew.now.difference(now.since).inMinutes));
    // With how far it is, where the column has room for that.
    String whatOf(AtWork now, int room) {
      final title = w.text(taskOf(now)!.title);
      if (now case AtWork(:final done?, :final of?)) {
        final all = [title, w.countOf(done, of)].join(w.listSeparator);
        if (_columnFor(context, 0, [all]) <= room) return all;
      }
      return title;
    }

    // Each face is built once, and not with every second of the work.
    final faces = <String, Widget>{};
    Widget faceOf(String who) =>
        faces[who] ??= _Face(who, size: 16, named: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(w.atWorkNow),
        ListenableBuilder(
          listenable: Listenable.merge([crew.seconds, crew.pictures]),
          builder: (context, _) {
            // By who it is: what they are at changes with every picture described.
            final all = {
              for (final now in crew.atWork)
                if (taskOf(now) != null) now.who: now,
            };
            final time = _columnFor(context, 60, all.values.map(timeOf));
            return LayoutBuilder(
              builder: (context, box) {
                final room = _restOf(
                  context,
                  box.maxWidth,
                  _columnOf(context, 72 + 100) + time,
                );
                return Win95Table<String>(
                  semanticLabel: w.atWorkNow,
                  columns: [
                    Win95TableColumn(
                      label: w.who,
                      textOf: crew.shortName,
                      width: _columnOf(context, 72),
                    ),
                    Win95TableColumn(
                      label: w.aTask,
                      textOf: (who) => whatOf(all[who]!, room),
                      width: room,
                    ),
                    Win95TableColumn(
                      label: w.project,
                      textOf: (who) =>
                          c.projectName(taskOf(all[who]!)!.project),
                      width: _columnOf(context, 100),
                    ),
                    Win95TableColumn(
                      label: w.time,
                      textOf: (who) => timeOf(all[who]!),
                      width: time,
                      numeric: true,
                    ),
                  ],
                  rows: [...all.keys],
                  selected: const {},
                  onSelected: (chosen) {
                    if (chosen.firstOrNull case final who?) {
                      context.host.open(taskOf(all[who]!)!);
                    }
                  },
                  iconOf: faceOf,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// The way to the talk that a question came from.
class _ToTalk extends StatelessWidget {
  const _ToTalk(this.need);

  final Need need;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, host = context.host;
    final talk = _talkOf(crew, need);
    return Win95Link(
      semanticLabel: w.openTheTalkIn(crew.titleOf(talk)),
      onPressed: () => switch (talk.project) {
        final project? => host.openRoom(project),
        null => host.openTalk(talk.id),
      },
      child: Text(w.openTheTalk),
    );
  }
}

/// The chosen question as a mail: who asks and what on the grey, and on white all
/// that is needed to answer it.
class _Mail extends StatelessWidget {
  const _Mail(this.need, {super.key});

  final Need need;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words;
    final c = context.look.colors, text = context.kit.text(context);
    final lines = [
      (w.from, [crew.shortName(need.agent), crew.stamp(need.at)].join(w.dot)),
      (w.subject, askOf(w, need)),
    ];
    final names = [
      for (final (name, _) in lines)
        widthOfAll(context, [TextSpan(text: '$name:')], text.name),
    ].reduce(math.max);
    return Win95Paint(
      painter: (canvas) =>
          canvas.rect(0, 0, canvas.width, canvas.height, c.field),
      foregroundPainter: (canvas) => canvas.edge(Win95Edge.field, c),
      child: Padding(
        padding: EdgeInsets.all(context.px(2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Win95Paint(
              painter: (canvas) => canvas
                ..rect(0, 0, canvas.width, canvas.height, c.face)
                ..rect(0, canvas.height - 1, canvas.width, 1, c.shadow),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.px(8),
                  vertical: context.px(5),
                ),
                child: Row(
                  spacing: context.px(12),
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (i, (name, value)) in lines.indexed)
                            Semantics(
                              header: i == 1,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: names + context.px(8),
                                    child: ExcludeSemantics(
                                      child: KitText(
                                        '$name:',
                                        style: text.name,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: KitText(value, style: text.row),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    _ToTalk(need),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(context.px(8)),
              child: NeedBody(need),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chosen question in the hand: a little window with who asks on its title.
class _Asks extends StatelessWidget {
  const _Asks(this.need, {super.key});

  final Need need;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words;
    final look = context.look,
        c = look.colors,
        text = context.kit.text(context);
    final talk = _talkOf(crew, need);
    final onTitle = look.textTheme.title.copyWith(color: c.onTitle);
    return _Raised(
      child: Padding(
        padding: EdgeInsets.all(context.px(3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Win95Paint(
              minSize: (0, 24),
              painter: (canvas) {
                // A title of 1995 has one colour.
                const steps = 64;
                final end = look.year == Win95Year.y1995 ? c.title : c.titleEnd;
                for (var i = 0; i < steps; i++) {
                  final x = canvas.width * i ~/ steps;
                  canvas.rect(
                    x,
                    0,
                    canvas.width * (i + 1) ~/ steps - x,
                    canvas.height,
                    Color.lerp(c.title, end, i / (steps - 1))!,
                  );
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.px(6),
                  vertical: context.px(4),
                ),
                child: Row(
                  spacing: context.px(6),
                  children: [
                    const _Drawing(_Pictures.agent),
                    Expanded(
                      child: KitText(
                        [
                          crew.shortName(need.agent),
                          if (talk.isRoom) crew.titleOf(talk),
                        ].join(w.dot),
                        style: onTitle,
                      ),
                    ),
                    KitText(
                      crew.stamp(need.at),
                      style: look.textTheme.caption.copyWith(color: c.onTitle),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(context.px(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: context.px(10),
                children: [
                  Row(
                    spacing: context.px(10),
                    children: [
                      const Win95Picture(_Pictures.question),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: KitText(askOf(w, need), style: text.name),
                        ),
                      ),
                    ],
                  ),
                  NeedBody(need),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _ToTalk(need),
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
        child: context.inHand
            ? _Lit(now.difference(running?.start ?? now), isOn: active)
            : Win95Paint(
                painter: (canvas) => canvas
                  ..rect(0, 0, canvas.width, canvas.height, colors.field)
                  ..edge(Win95Edge.field, colors),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.px(12),
                    vertical: context.px(4),
                  ),
                  child: KitText(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    style: t.title.copyWith(
                      color: active ? colors.fieldText : colors.disabledText,
                    ),
                  ),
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
    final stop = Win95Button(
      icon: Win95Picture(active ? _Pictures.stop : _Pictures.play),
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    final turn = Win95Button(
      icon: const Win95Picture(_Pictures.swap),
      onPressed: choices.isEmpty ? null : () => _switchTask(context),
      child: Text(w.switchTask),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.px(1),
      children: [
        KitText(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          style: t.title.copyWith(color: colors.text),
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
    return Win95GroupBox(
      label: Text(w.timerBox),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth / StintTextSize.of(context) >= 560;
          // Large words leave no room for the time beside them.
          final under =
              !context.inHand && box.maxWidth / StintTextSize.of(context) < 260;
          final first = Row(
            spacing: context.px(10),
            children: [
              if (!context.inHand) const Win95Picture(_Pictures.watch),
              Expanded(
                child: under
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: context.px(4),
                        children: [words, time],
                      )
                    : words,
              ),
              if (!under && !context.inHand) time,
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
                    if (context.inHand) time,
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
          : KitText(
              w.progress(tasks.where((t) => t.done).length, tasks.length),
            ),
      child: tasks.isEmpty
          ? Win95List(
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
                builder: (row) => Win95ReorderableListView<Task>(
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
    final name = KitText(
      w.text(task.title),
      style: (running ? t.title : t.body).copyWith(
        color: task.done ? colors.secondaryText : colors.text,
        decoration: task.done ? TextDecoration.lineThrough : null,
      ),
    );
    final facts = KitText(
      [c.projectName(task.project), if (running) w.runningTimer].join(w.dot),
      style: t.caption.copyWith(color: colors.secondaryText),
    );
    return Win95Checkbox(
      key: ValueKey('plan-${task.id}'),
      value: task.done,
      onChanged: (_) => c.changeTasks([task.id], done: !task.done),
      semanticLabel: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      // On a desk a line for each, as in a table.
      label: context.inHand || Win95Theme.isTouched(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [name, facts],
            )
          : Row(
              spacing: context.px(8),
              children: [
                Expanded(flex: 3, child: name),
                Expanded(flex: 2, child: facts),
              ],
            ),
    );
  }
}

/// The time in lit segments on black.
class _Lit extends StatelessWidget {
  const _Lit(this.time, {required this.isOn});

  final Duration time;
  final bool isOn;

  /// The segments of each digit: a to f clockwise from the top, and g between.
  static const _segments = [
    'abcdef', 'bc', 'abged', 'abgcd', 'fgbc', //
    'afgcd', 'afgedc', 'abc', 'abcdefg', 'abfgcd',
  ];
  static const _out = Color(0xFF003800);

  @override
  Widget build(BuildContext context) {
    final lit = isOn ? const Color(0xFF00FF00) : const Color(0xFF007000);
    final seconds = math.max(0, time.inSeconds);
    final signs = [
      seconds ~/ 3600,
      seconds ~/ 60 % 60,
      seconds % 60,
    ].map((n) => '$n'.padLeft(2, '0')).join(':');
    // Digits run from left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Win95Paint(
        minSize: (172, 54),
        painter: (canvas) {
          canvas
            ..rect(0, 0, canvas.width, canvas.height, const Color(0xFF000000))
            ..edge(Win95Edge.field, context.look.colors);
          var x = (canvas.width - 171) ~/ 2;
          const y = 9;
          for (final sign in signs.split('')) {
            if (sign == ':') {
              canvas
                ..rect(x + 3, y + 10, 4, 4, lit)
                ..rect(x + 3, y + 23, 4, 4, lit);
              x += 13;
              continue;
            }
            final on = _segments[int.parse(sign)];
            Color colorOf(String segment) => on.contains(segment) ? lit : _out;
            for (final (segment, top) in [
              ('a', y),
              ('g', y + 16),
              ('d', y + 32),
            ]) {
              final color = colorOf(segment);
              canvas
                ..rect(x + 3, top, 14, 1, color)
                ..rect(x + 2, top + 1, 16, 2, color)
                ..rect(x + 3, top + 3, 14, 1, color);
            }
            for (final (segment, left, top) in [
              ('f', x, y + 3),
              ('b', x + 16, y + 3),
              ('e', x, y + 19),
              ('c', x + 16, y + 19),
            ]) {
              final color = colorOf(segment);
              canvas
                ..rect(left, top + 1, 1, 12, color)
                ..rect(left + 1, top, 2, 14, color)
                ..rect(left + 3, top + 1, 1, 12, color);
            }
            x += 25;
          }
        },
        child: SizedBox(height: context.px(54), width: double.infinity),
      ),
    );
  }
}
