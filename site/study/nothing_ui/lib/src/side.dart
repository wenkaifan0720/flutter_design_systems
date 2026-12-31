part of '../stint_nothing.dart';

/// Everything there is to open, beside the page of a wide window: the places,
/// the projects and the chats, each with what is new in it. At the foot stands
/// what runs, on every page but Today, and Maya.
class _SideList extends StatefulWidget {
  const _SideList();

  @override
  State<_SideList> createState() => _SideListState();
}

class _SideListState extends State<_SideList> {
  /// The row of what is open.
  _SideRowState? open;

  /// How high the list is.
  double? height;

  /// What stands under the list comes and goes, and the open row stays in sight.
  bool _measured(ScrollMetricsNotification list) {
    final next = list.metrics.viewportDimension;
    if (height != next && (open?.mounted ?? false)) open!.show();
    height = next;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    final host = context.workspace, type = context.look.textTheme;
    final needs = crew.needs.length;
    final larger = (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 1);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: type.label.copyWith(color: context.colors.inkMuted),
        ),
      ),
    );
    return SafeArea(
      right: false,
      left: false,
      child: SizedBox(
        // Its names have room to grow with the text.
        width: 280 + 80.0 * larger,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(28, 18, 8, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Stint',
                      style: NothingTextTheme.sized(type.headline, 26),
                    ),
                  ),
                  Builder(
                    builder: (anchor) => NothingTooltip(
                      message: w.startNew,
                      child: NothingIconButton.primary(
                        icon: const NothingIcon(NothingIcons.add),
                        semanticLabel: w.startNew,
                        onPressed: () => host.startNew(anchor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 0),
              child: _SearchPill(key: host.commandSpot),
            ),
            Expanded(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _measured,
                child: FadesUnder(
                  ground: context.colors.page,
                  height: 12,
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      8,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 2,
                      children: [
                        for (final place in const [
                          Place.today,
                          Place.tasks,
                          Place.time,
                        ])
                          _SideRow(
                            w.nameOf(place),
                            sign: kit.sign(signOfPlace(place)),
                            isOpen: c.place == place,
                            count: place == Place.today ? needs : 0,
                            counted: w.questionCount(needs),
                            onPressed: () => host.go(place),
                          ),
                        heading(w.projects),
                        for (final project in c.projects)
                          _SideRow(
                            c.projectName(project.id),
                            sign: NothingIcon(
                              _projectIcon(context, project.id),
                            ),
                            isOpen:
                                c.place == Place.projects &&
                                c.openedProject == project.id,
                            count: crew.roomOf(project.id).unread,
                            counted: w.unreadCount(
                              crew.roomOf(project.id).unread,
                            ),
                            onPressed: () => host.openRoom(project.id),
                          ),
                        _SideRow(
                          w.allProjects,
                          sign: kit.sign(StudioSign.projects),
                          isOpen:
                              c.place == Place.projects &&
                              c.openedProject == null,
                          onPressed: () => host.go(Place.projects),
                        ),
                        heading(w.nameOf(Place.chats)),
                        NothingAnimatedRows<Talk>(
                          items: crew.chats,
                          keyOf: (talk) => talk.id,
                          spacing: 2,
                          itemBuilder: (context, talk) {
                            final agent = switch (talk.only) {
                              final who? => agentOf(who),
                              null => null,
                            };
                            return _SideRow(
                              agent?.name ?? crew.titleOf(talk),
                              sign: TalkFace(talk, size: 28),
                              isOpen:
                                  c.place == Place.chats &&
                                  c.openedChat == talk.id,
                              count: talk.unread,
                              counted: w.unreadCount(talk.unread),
                              state: agent == null
                                  ? null
                                  : crew.stateOf(agent.id),
                              onPressed: () => host.openTalk(talk.id),
                            );
                          },
                        ),
                        if (c.place == Place.chats &&
                            (c.openedChat == null || c.openedChat == 'new'))
                          _SideRow(
                            w.newChat,
                            sign: kit.sign(StudioSign.write),
                            isOpen: true,
                            onPressed: host.newChat,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (c.place != Place.today) const _Running(),
                  _SideRow(
                    c.personName('maya'),
                    said: '${w.settings}, ${c.personName('maya')}',
                    sign: kit.face(context, 'maya', size: 28),
                    isOpen: c.place == Place.settings,
                    onPressed: () => host.go(Place.settings),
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

/// One of them: its sign, its name, and at the end what an agent is at and how
/// much is new.
class _SideRow extends StatefulWidget {
  const _SideRow(
    this.label, {
    required this.sign,
    required this.isOpen,
    required this.onPressed,
    this.said,
    this.count = 0,
    this.counted,
    this.state,
  });

  final String label;

  /// What a screen reader hears for the [label].
  final String? said;
  final Widget sign;
  final bool isOpen;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;

  @override
  State<_SideRow> createState() => _SideRowState();
}

class _SideRowState extends State<_SideRow> {
  @override
  void initState() {
    super.initState();
    if (widget.isOpen) show();
  }

  @override
  void didUpdateWidget(_SideRow old) {
    super.didUpdateWidget(old);
    if (widget.isOpen && !old.isOpen) show();
  }

  /// Brings the row whole into sight, with the list's own room round it.
  void show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !widget.isOpen) return;
    context.findAncestorStateOfType<_SideListState>()?.open = this;
    final row = context.findRenderObject()! as RenderBox;
    row.showOnScreen(rect: (Offset.zero & row.size).inflate(16));
  });

  @override
  Widget build(BuildContext context) {
    final _SideRow(
      :label,
      :sign,
      :isOpen,
      :onPressed,
      :said,
      :count,
      :counted,
      :state,
    ) = widget;
    final asks = state == RawWorkState.needsYou || state == RawWorkState.paused;
    final marked = asks || state == RawWorkState.working;
    return StintSideRow(
      child: NothingListTile(
        selected: isOpen,
        onTap: onPressed,
        semanticLabel: [
          said ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        style: const NothingStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 40)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          ),
        ),
        // One width, so that the names share an edge.
        leading: ExcludeSemantics(
          child: SizedBox(
            width: math.max(28, MediaQuery.textScalerOf(context).scale(22)),
            child: Center(heightFactor: 1, child: sign),
          ),
        ),
        // The row's own label says it.
        title: ExcludeSemantics(child: Text(label)),
        trailing: !asks && count == 0
            ? null
            : ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    // Its glyph plays while it works; that needs no mark.
                    if (asks) NothingWorkMark(state: state!, size: 18),
                    if (count > 0) _New(count),
                  ],
                ),
              ),
      ),
    );
  }
}

/// How much is new: a red dot and the count.
class _New extends StatelessWidget {
  const _New(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Text(context.words.number(count)),
      SizedBox.square(
        dimension: 7,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.danger,
          ),
        ),
      ),
    ],
  );
}

/// The way to Search, drawn as the field it opens.
class _SearchPill extends StatelessWidget {
  const _SearchPill({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.look.textTheme, w = context.words;
    return RawButton(
      onPressed: context.workspace.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) {
        final c = context.colors;
        return NothingSurface(
          face: NothingFace(
            fill: states.contains(WidgetState.pressed)
                ? c.pressed(c.card)
                : states.contains(WidgetState.hovered)
                ? c.hovered(c.card)
                : c.card,
            radius: context.look.corners.control,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                spacing: 12,
                children: [
                  NothingIcon(NothingIcons.search, size: 20, color: c.inkMuted),
                  Expanded(
                    child: Text(
                      w.searchOrAsk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.body.copyWith(color: c.inkMuted),
                    ),
                  ),
                  Text(
                    stintShortcut(context, LogicalKeyboardKey.keyK),
                    textDirection: TextDirection.ltr,
                    style: type.secondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The timer that runs, small, for every page but Today.
class _Running extends StatelessWidget {
  const _Running();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final timer = c.data.timer, task = host.timer.task;
    if (timer == null || task == null) return const SizedBox.shrink();
    final type = context.look.textTheme, text = w.text(task.title);
    return NothingCard(
      onTap: () => host.showTimer(),
      semanticLabel: [w.runningTimer, text].join(w.listSeparator),
      style: const NothingStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
      ),
      child: ExcludeSemantics(
        child: Row(
          spacing: 12,
          children: [
            _Ticks(
              builder: (now) => NothingGauge.dial(
                value: now.difference(timer.start).inSeconds / 60 % 60,
                max: 60,
                size: 48,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Ticks(
                    builder: (now) => Text(
                      w.elapsed(now.difference(timer.start)),
                      textDirection: TextDirection.ltr,
                      style: NothingTextTheme.sized(type.clock, 19),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.secondary,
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
