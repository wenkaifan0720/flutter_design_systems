part of '../stint_pixel_art.dart';

/// The bar at the foot of the game: the companions and what they are at, and on
/// Today and Time what Maya is at, for how long, and how much of it is left. A
/// phone has it there alone, with room for the timer and no more.
class _Status extends StatelessWidget {
  const _Status();

  /// Whether the page that is open has the timer.
  static bool timedIn(BuildContext context) => switch (context.crew.c.place) {
    Place.today || Place.time => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, grid = context.grid;
    final phone = context.isPhone;
    return RawToasterKeepClear(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: StintGroup(
          child: PixelPaint(
            painter: (canvas) => canvas
              ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
              ..rect(0, 0, canvas.width, 1, c.edge)
              ..rect(0, 1, canvas.width, 1, c.surface.light),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: grid.art(phone ? 7 : 8),
                vertical: grid.art(phone ? 4 : 5),
              ),
              child: LayoutBuilder(
                builder: (context, box) {
                  // How much of the bar's words there is room for.
                  final room = grid.floor(box.maxWidth) / context.readersSize;
                  Widget timer(_Room room, [double words = 0]) => KeyedSubtree(
                    key: context.game.timerSpot,
                    child: _Timer(room, words: words),
                  );
                  if (!timedIn(context)) {
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _Party(
                        named: _Party.widthOf(context) <= box.maxWidth,
                      ),
                    );
                  }
                  final some =
                      room >= 380 &&
                      _Party.facesWidthOf(context) +
                              _Timer.widthOf(context, _Room.some) +
                              grid.art(12) <=
                          box.maxWidth;
                  if (phone || !some) {
                    return Row(
                      children: [
                        if (!phone && room >= 280) ...[
                          const _Party(named: false),
                          const PixelGapX(8),
                        ],
                        Expanded(child: timer(_Room.little)),
                      ],
                    );
                  }
                  // What the companions' names leave the timer's words.
                  final words =
                      box.maxWidth -
                      _Party.widthOf(context) -
                      grid.art(12) -
                      _Timer._besideWords(context);
                  final roomy =
                      room >= 560 && words >= _Timer._least(context, _Room.all);
                  return Row(
                    children: [
                      _Party(named: roomy),
                      const Spacer(),
                      timer(roomy ? _Room.all : _Room.some, words),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much the timer can say.
enum _Room { little, some, all }

/// The companions side by side, each with what they are at over them.
class _Party extends StatelessWidget {
  const _Party({required this.named});

  /// Whether there is room for their names, and for what they are at.
  final bool named;

  /// How wide their faces are, each with its mark and the room beside it.
  static double facesWidthOf(BuildContext context) =>
      context.grid.art(agents.length * (29 + 2 * 5));

  /// How wide they are, named.
  static double widthOf(BuildContext context) {
    final grid = context.grid, crew = context.crew, w = context.words;
    final style = context.px.textTheme.body;
    double wide(String text) =>
        widthOfAll(context, [TextSpan(text: text)], style);
    return agents.fold(
      0,
      (sum, agent) =>
          sum +
          math.max(
            wide(agent.name),
            wide(w.agentState(crew.stateOf(agent.id))),
          ) +
          // The face, the gaps and the mark or the count.
          grid.art(24 + 15 + 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.px, grid = context.grid;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final agent in agents)
          () {
            final talk = crew.chats
                .where((talk) => talk.only == agent.id)
                .firstOrNull;
            final state = crew.stateOf(agent.id), unread = talk?.unread ?? 0;
            final busy =
                state != RawWorkState.waiting && state != RawWorkState.done;
            return _Press(
              label: [
                agent.name,
                if (unread > 0) w.unreadCount(unread),
                w.agentState(state),
              ].join(w.listSeparator),
              selected:
                  c.place == Place.chats &&
                  talk != null &&
                  c.openedChat == talk.id,
              onPressed: () => host.message(agent.id),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: grid.art(5),
                  vertical: grid.art(2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (named)
                      _Face(agent.id, size: grid.art(24))
                    else
                      // Its mark beside its ear, in room of its own.
                      SizedBox(
                        width: grid.art(29),
                        height: grid.art(24),
                        child: Stack(
                          children: [
                            _Face(agent.id, size: grid.art(24)),
                            if (busy)
                              PositionedDirectional(
                                top: 0,
                                end: 0,
                                // As large as the face in large text, it would
                                // cover it: neither grows.
                                child: PixelTheme.withClampedTextScaling(
                                  maxScaleFactor: 1,
                                  child: PixelWorkMark(state: state),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (named) ...[
                      const PixelGapX(5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _set(agent.name, t.textTheme.body),
                              if (unread > 0) ...[
                                const PixelGapX(3),
                                _Count(unread),
                              ],
                            ],
                          ),
                          Row(
                            children: [
                              if (busy) ...[
                                PixelWorkMark(state: state),
                                const PixelGapX(2),
                              ],
                              _set(
                                w.agentState(state),
                                context.kit.text(context).quiet,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }(),
      ],
    );
  }
}

/// How long Maya is at it, what it is, how much of its estimate is spent, and
/// the keys that stop and turn it. Stopped, it shows the task it would start.
class _Timer extends StatelessWidget {
  const _Timer(this.room, {this.words = 0});

  final _Room room;

  /// The room there is for its words where it can say all of them.
  final double words;

  /// How wide it is with the fewest words it has in [room], all or some of them.
  static double widthOf(BuildContext context, _Room room) =>
      _least(context, room) + _besideWords(context);

  static double _least(BuildContext context, _Room room) => context.grid.art(
    ((room == _Room.all ? 156 : 100) * context.readersSize).round(),
  );

  static double _besideWords(BuildContext context) =>
      widthOfTimer(context, context.px.textTheme.headline) +
      context.grid.art(16 + 18 + 4 + 18);

  // What is spent of an estimate takes more room in Spanish than in English.
  double _needs(BuildContext context, String said) => math.max(
    _least(context, room),
    context.grid.ceilExtent(
      widthOfAll(context, [
        TextSpan(text: said),
      ], context.kit.text(context).quiet),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.px, colors = t.colors;
    final text = context.kit.text(context), little = room == _Room.little;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;
    final large = context.isShort || largeText(context);

    Widget reading(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: PixelText(
          value,
          fit: true,
          textDirection: TextDirection.ltr,
          style: (little ? t.textTheme.title : t.textTheme.headline).copyWith(
            color: active ? colors.text : colors.textMuted,
          ),
        ),
      );
    }

    final clock = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
    final name = shown == null ? w.noTimerTasks : w.text(shown.title);
    // How much of the estimate is spent, in a bar and in words.
    Widget spent(Widget Function(Widget bar, String said) lay) =>
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (context, time) =>
              switch (active ? c.estimateAt(time.data!) : null) {
                (:final spent, :final estimate)? => lay(
                  ExcludeSemantics(
                    child: PixelProgressBar(
                      value: (spent / math.max(1, estimate)).clamp(0, 1),
                      color: spent > estimate ? colors.warning.face : null,
                    ),
                  ),
                  w.spentOfEstimate(spent, estimate),
                ),
                // Nothing of it yet: the bar keeps its height.
                null => lay(
                  const ExcludeSemantics(child: PixelProgressBar(value: 0)),
                  active
                      ? [
                          c.projectName(task.project),
                          w.since(running.start),
                        ].join(w.dot)
                      : w.stoppedTimer,
                ),
              },
        );
    final stop = PixelTooltip(
      message: active ? w.stopTimer : w.startTimer,
      child: PixelIconButton(
        icon: PixelIcon(
          active ? PixelIcons.stop : PixelIcons.play,
          color: colors.fill.onFace,
        ),
        semanticLabel: active ? w.stopTimer : w.startTimer,
        style: PixelStyle(
          slots: {PixelStyleSlots.ramp: WidgetStatePropertyAll(colors.fill)},
        ),
        onPressed: active
            ? c.stopTimer
            : next == null
            ? null
            : () => c.track(next.id),
      ),
    );
    final turn = _IconAct(
      icon: PixelIcons.swap,
      label: w.switchTask,
      act: choices.isEmpty
          ? null
          : () => _find(
              context,
              hint: w.switchTask,
              commands: [
                for (final task in choices)
                  PixelCommand(
                    label: w.text(task.title),
                    group: c.projectName(task.project),
                    onPressed: () =>
                        active ? c.track(task.id) : host.queue(task.id),
                  ),
              ],
            ),
    );
    if (little) {
      // The narrowest phones keep the time on one line, in large pixels too.
      final gap = PixelGapX(MediaQuery.sizeOf(context).width < 380 ? 3 : 6);
      return Row(
        children: [
          stop,
          gap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _set(name, text.row, lines: 1),
                const PixelGapY(1),
                spent(
                  (bar, said) => large
                      ? clock
                      : Row(
                          children: [
                            clock,
                            const PixelGapX(5),
                            Expanded(
                              child: Semantics(label: said, child: bar),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          gap,
          turn,
        ],
      );
    }
    final roomy = room == _Room.all;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        spent((bar, said) {
          final least = _least(context, room), needs = _needs(context, said);
          // The estimate is said whole or by the bar alone.
          final whole = roomy && needs <= words;
          return SizedBox(
            width: whole
                ? needs
                : roomy
                ? math.max(least, words)
                : least,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _set(name, text.row, lines: 1),
                const PixelGapY(2),
                if (whole) ...[
                  bar,
                  const PixelGapY(2),
                  _set(said, text.quiet, lines: 1),
                ] else
                  Semantics(label: said, child: bar),
              ],
            ),
          );
        }),
        const PixelGapX(8),
        clock,
        const PixelGapX(8),
        stop,
        const PixelGapX(4),
        turn,
      ],
    );
  }
}

/// Finds one of [commands] by its name, over any page.
Future<void> _find(
  BuildContext context, {
  required String hint,
  required List<PixelCommand> commands,
}) => showPixelCommandPalette(
  context,
  hintText: hint,
  emptyText: context.host.w.nothingHere,
  commands: commands,
);
