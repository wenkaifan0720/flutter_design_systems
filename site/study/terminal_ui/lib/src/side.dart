part of '../stint_terminal.dart';

/// The panes beside every page of a wide window, one under the other: the
/// places, the projects and the chats. The one the keys are in is lit, and in
/// each the line that is open.
class _SidePanes extends StatelessWidget {
  const _SidePanes();

  /// How many cells wide they are.
  static const _cols = 30;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final grid = context.termGrid, kit = context.kit;
    final needs = crew.needs.length;
    Widget add(String label, VoidCallback act) =>
        _SignKey(_signs[StudioSign.add]!, label: label, onPressed: act);
    return SizedBox(
      width: grid.cols(_cols),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top,
          bottom: grid.lineHeight / 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TermPane.list(
              title: const Text('stint'),
              trailing: Builder(
                builder: (anchor) =>
                    add(w.startNew, () => host.startNew(anchor)),
              ),
              children: [
                _SideLine(
                  key: context.terminal.commandSpot,
                  w.searchOrAsk,
                  leading: Builder(
                    builder: (context) =>
                        Text('/', style: context.termTheme.dimStyle),
                  ),
                  end: termKeysShown(context)
                      ? Text(termKeyLabel(stintKey(LogicalKeyboardKey.keyK)))
                      : null,
                  onPressed: context.terminal.openSearch,
                ),
                for (final place in const [
                  Place.today,
                  Place.tasks,
                  Place.time,
                ])
                  _SideLine(
                    w.nameOf(place),
                    leading: kit.sign(signOfPlace(place)),
                    selected: c.place == place,
                    count: place == Place.today ? needs : 0,
                    counted: w.questionCount(needs),
                    shortcut: _placeKeys[place],
                    onPressed: () => host.go(place),
                  ),
              ],
            ),
            TermPane.list(
              title: Text(w.projects),
              trailing: add(w.newProject, host.newProject),
              children: [
                for (final project in c.projects)
                  _SideLine(
                    c.projectName(project.id),
                    leading: kit.projectMark(context, project.id),
                    selected:
                        c.place == Place.projects &&
                        c.openedProject == project.id,
                    count: crew.roomOf(project.id).unread,
                    counted: w.unreadCount(crew.roomOf(project.id).unread),
                    onPressed: () => host.openRoom(project.id),
                  ),
                _SideLine(
                  w.allProjects,
                  leading: Text(context.termGlyphs.more),
                  selected:
                      c.place == Place.projects && c.openedProject == null,
                  shortcut: _placeKeys[Place.projects],
                  onPressed: () => host.go(Place.projects),
                ),
              ],
            ),
            TermPane.list(
              title: Text(w.nameOf(Place.chats)),
              trailing: add(w.newChat, host.newChat),
              children: [
                kit.rows<Talk>(
                  crew.chats,
                  keyOf: (talk) => talk.id,
                  builder: (context, talk) {
                    final only = talk.only;
                    final agent = only == null ? null : agentOf(only);
                    return _SideLine(
                      agent?.name ?? crew.titleOf(talk),
                      // In the row's own ink where the row is filled.
                      leading: Builder(
                        builder: (context) => Text(
                          agent != null
                              ? _agentSign
                              : only != null
                              ? _personSign
                              : _groupSign,
                          style: TextStyle(
                            color: only == null ? null : _inkOf(context, only),
                          ),
                        ),
                      ),
                      selected:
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
                  _SideLine(
                    w.newChat,
                    leading: kit.sign(StudioSign.write),
                    selected: true,
                    onPressed: host.newChat,
                  ),
              ],
            ),
            TermPane.list(
              children: [
                _SideLine(
                  c.personName('maya'),
                  spoken: '${w.settings}, ${c.personName('maya')}',
                  leading: kit.sign(StudioSign.settings),
                  selected: c.place == Place.settings,
                  shortcut: _placeKeys[Place.settings],
                  onPressed: () => host.go(Place.settings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A line of the panes beside the page: where it leads, what an agent is at,
/// how much is new there, and the key that goes there.
class _SideLine extends StatelessWidget {
  const _SideLine(
    this.label, {
    super.key,
    required this.leading,
    this.selected = false,
    this.count = 0,
    this.counted,
    this.state,
    this.shortcut,
    this.end,
    this.spoken,
    required this.onPressed,
  });

  final String label;

  final Widget leading;
  final bool selected;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;
  final SingleActivator? shortcut;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    final ends = [
      if (marked) TermWorkMark(state: state!),
      if (count > 0)
        Builder(
          builder: (context) => Text(
            w.number(count),
            style: context.termTheme.boldStyle.copyWith(
              color: selected ? null : context.termTheme.warning,
            ),
          ),
        ),
      if (shortcut case final key? when termKeysShown(context))
        Text(termKeyLabel(key)),
      ?end,
    ];
    return StintSideRow(
      child: TermListTile(
        leading: SizedBox(
          width: context.termGrid.cellWidth,
          child: Center(child: leading),
        ),
        title: Text(label),
        trailing: ends.isEmpty
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: context.termGrid.cellWidth,
                children: ends,
              ),
        selected: selected,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) w.agentState(state!),
        ].join(w.listSeparator),
        onTap: onPressed,
      ),
    );
  }
}
