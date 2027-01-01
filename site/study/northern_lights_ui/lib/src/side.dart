part of '../stint_northern_lights.dart';

/// Everything there is to open, beside the page: the places, the
/// projects and the chats, each with what is new in it. What is open stands on a
/// brighter panel; the sky comes up only in an agent that is at work.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    final text = kit.text(context);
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
          _Key(AuroraIcons.add, label: add, onPressed: act),
        ],
      ),
    );
    return SizedBox(
      // With it a page at 1440 fills its room, and keeps its place when a task
      // opens beside the list.
      width: 296 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(32, 0, 20, 0),
            // On the page title's line, the middle of its bar.
            child: StintSideName(
              middle: _Bar.height / 2,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Stint',
                      maxLines: 1,
                      style: context.aurora.textTheme.headline.copyWith(
                        fontSize: 26,
                        height: 32 / 26,
                      ),
                    ),
                  ),
                  context.office._startNew,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
            child: _SearchWell(key: context.office.commandSpot),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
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
                      mark: AuroraIcon(_signOf(context, project.id), size: 18),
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
                    open: c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  AuroraAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    spacing: 4,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _SideRow(
                        agent?.name ?? crew.titleOf(talk),
                        mark: TalkFace(talk, size: 24),
                        open: c.place == Place.chats && c.openedChat == talk.id,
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: _SideRow(
              c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              mark: kit.face(context, 'maya', size: 28),
              open: c.place == Place.settings,
              end: kit.sign(StudioSign.settings, size: 18, color: text.faint),
              onPressed: () => host.go(Place.settings),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way to Search: a well, as the fields are, with the keys that open it.
class _SearchWell extends StatelessWidget {
  const _SearchWell({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.aurora.colors, w = context.words;
    final text = context.kit.text(context);
    return RawButton(
      onPressed: context.office.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => AuroraSurface(
        effects: context.aurora.effects,
        states: states,
        face: AuroraFace(fill: c.well, hairline: .07, radius: 13),
        child: ConstrainedBox(
          // As high as the search of a page.
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).inputOn() == RawInput.touch
                ? 44
                : 38,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                AuroraIcon(AuroraIcons.search, size: 18, color: c.inkMuted),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.quiet,
                  ),
                ),
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: text.small,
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
    final c = context.aurora.colors, text = context.kit.text(context);
    // One at work is lit.
    final marked = switch (state) {
      RawWorkState.needsYou || RawWorkState.paused => true,
      _ => false,
    };
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          spacing: 10,
          children: [
            IconTheme.merge(
              data: IconThemeData(color: open ? c.ink : c.inkMuted),
              // In large text a sign grows to this square and stays in the
              // middle of the row.
              child: SizedBox.square(
                dimension: 28 * context.kit.faceGrowth(context),
                child: Center(child: mark),
              ),
            ),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.row.copyWith(fontSize: 15, height: 20 / 15),
              ),
            ),
            if (marked)
              AuroraWorkMark(style: context.unlit, state: state!, size: 18),
            if (count > 0) _Count(count),
            ?end,
          ],
        ),
      ),
    );
    return StintOpenRow(
      open: open,
      child: RawButton(
        onPressed: onPressed,
        selected: open,
        semanticSelected: open,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked || state == RawWorkState.working)
            context.words.agentState(state!),
        ].join(context.words.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => _Pressed(
          states,
          child: AuroraSurface(
            states: states,
            effects: context.aurora.effects,
            face: AuroraFace(
              fill: open ? c.chosen : c.piece,
              hairline: open ? .055 : .03,
              radius: 12,
              opacity:
                  open ||
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused)
                  ? 1
                  : 0,
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}
