part of '../stint_keycap.dart';

/// Everything there is to open, printed on the case beside the page: the places,
/// the projects and the chats, each with what is new in it. What is open is a
/// key held down.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    final theme = context.keycapTheme, text = kit.text(context);
    Widget heading(String title, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 18, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: text.quiet),
            ),
          ),
          _PrintedKey(LucideIcons.plus, label: add, onPressed: act),
        ],
      ),
    );
    return DecoratedBox(
      // The case goes on to the window's edge; a seam parts it from the page.
      decoration: BoxDecoration(
        border: BorderDirectional(
          end: BorderSide(color: theme.colors.hairline),
        ),
      ),
      child: SizedBox(
        width: 280 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(28, 0, 16, 0),
              // On the page title's line, the middle of its bar.
              child: StintSideName(
                middle: context.barHeight / 2,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Stint',
                        maxLines: 1,
                        style: theme.textTheme.title,
                      ),
                    ),
                    context.desk._startNew,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: _SearchWell(key: context.desk.commandSpot),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                        mark: kit.sign(signOfPlace(place), size: 20),
                        open: c.place == place,
                        count: place == Place.today ? needs : 0,
                        counted: w.questionCount(needs),
                        onPressed: () => host.go(place),
                      ),
                    heading(w.projects, w.newProject, host.newProject),
                    for (final project in c.projects)
                      _SideRow(
                        c.projectName(project.id),
                        mark: _ProjectMark(project.id, size: 24),
                        open:
                            c.place == Place.projects &&
                            c.openedProject == project.id,
                        count: crew.roomOf(project.id).unread,
                        counted: w.unreadCount(crew.roomOf(project.id).unread),
                        onPressed: () => host.openRoom(project.id),
                      ),
                    _SideRow(
                      w.allProjects,
                      mark: kit.sign(StudioSign.projects, size: 18),
                      open:
                          c.place == Place.projects && c.openedProject == null,
                      onPressed: () => host.go(Place.projects),
                    ),
                    heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                    KeycapAnimatedRows<Talk>(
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
                          mark: TalkFace(talk, size: 24),
                          open:
                              c.place == Place.chats && c.openedChat == talk.id,
                          count: talk.unread,
                          counted: w.unreadCount(talk.unread),
                          state: agent == null ? null : crew.stateOf(agent.id),
                          onPressed: () => host.openTalk(talk.id),
                        );
                      },
                    ),
                    if (c.place == Place.chats &&
                        (c.openedChat == null || c.openedChat == 'new'))
                      _SideRow(
                        w.newChat,
                        mark: kit.sign(StudioSign.write, size: 18),
                        open: true,
                        onPressed: host.newChat,
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: _SideRow(
                c.personName('maya'),
                spoken: '${w.settings}, ${c.personName('maya')}',
                mark: const _Face('maya', size: 24),
                open: c.place == Place.settings,
                end: kit.sign(StudioSign.settings, size: 18, color: text.faint),
                onPressed: () => host.go(Place.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The way to Search: a well, as the fields are, with the keys that open it
/// lying in it.
class _SearchWell extends StatelessWidget {
  const _SearchWell({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme, c = theme.colors, w = context.words;
    final keys = rawShortcutKeys(context, stintKey(LogicalKeyboardKey.keyK));
    return RawButton(
      onPressed: context.desk.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => KeycapWell(
        radius: BorderRadius.circular(theme.radius(RawCorner.small)),
        backgroundColor: states.contains(WidgetState.pressed)
            ? c.wellPressed
            : null,
        borderColor: states.contains(WidgetState.focused)
            ? keycapFocusLight(c)
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 7, 6),
            child: Row(
              spacing: KeycapSpacing.small,
              children: [
                Icon(LucideIcons.search, size: 18, color: c.textMuted),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.kit.text(context).quiet,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: KeycapShortcut(
                    semanticLabel: keys.join('+'),
                    keys: [for (final key in keys) Text(key)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One of them: its mark, its name, and at the end what an agent is at and how
/// much is new.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.mark,
    required this.open,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final Widget mark;
  final bool open;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme, c = theme.colors;
    final text = context.kit.text(context);
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: open,
      child: RawButton(
        onPressed: onPressed,
        selected: open,
        semanticSelected: open,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => AnimatedKeycapCap(
          decoration: _placeFace(
            theme,
            open: open,
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
          ),
          walls: keycapWalls(theme, 40, KeycapStrength.half),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                spacing: 10,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      color: open ? c.latchedLegend : c.textMuted,
                    ),
                    child: SizedBox(width: 24, child: Center(child: mark)),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (open ? text.name : text.row).copyWith(
                        color: open ? c.latchedLegend : null,
                      ),
                    ),
                  ),
                  if (marked) KeycapWorkMark(state: state!, size: 18),
                  if (count > 0) KeycapBadge(count: count, semanticLabel: ''),
                  ?end,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A place in the side list: printed on the case, or, where it is [open], on a
/// key. A press brings the key up under the finger.
KeycapCapDecoration _placeFace(
  KeycapThemeData theme, {
  required bool open,
  required bool pressed,
  required bool focused,
}) {
  final face = keycapKeyDecoration(
    theme,
    KeycapKind.alpha,
    {if (pressed) WidgetState.pressed, if (focused) WidgetState.focused},
    chosen: open,
    strength: KeycapStrength.half,
    ground: KeycapGround.plate,
  );
  return open || pressed ? face : face.printed();
}
