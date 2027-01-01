part of '../stint_one_design.dart';

extension _Side on _WorkspaceState {
  /// What stands under the places at a wide window's side: the
  /// projects and the chats.
  List<Widget> _side() => [
    _SideName(w.projects),
    for (final project in c.projects)
      OneSideItem(
        icon: _ProjectTile(project.id, size: 22),
        label: c.projectName(project.id),
        badge: _new(crew.roomOf(project.id).unread),
        selected: c.place == Place.projects && c.openedProject == project.id,
        onPressed: () => openRoom(project.id),
      ),
    _SideName(w.nameOf(Place.chats)),
    for (final talk in crew.chats)
      StintOpenRow(
        key: ValueKey(talk.id),
        open: c.place == Place.chats && c.openedChat == talk.id,
        child: OneSideItem(
          icon: TalkFace(talk, size: 22),
          label: switch (talk.only) {
            final who? => crew.shortName(who),
            null => crew.titleOf(talk),
          },
          badge: _new(talk.unread),
          selected: c.place == Place.chats && c.openedChat == talk.id,
          onPressed: () => openTalk(talk.id),
        ),
      ),
  ];

  String? _new(int count) => count == 0 ? null : w.number(count);
}

/// The name over a part of the list at the side; without the names a dotted
/// line.
class _SideName extends StatelessWidget {
  const _SideName(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < 160
        ? const Padding(
            padding: EdgeInsets.fromLTRB(6, 6, 6, 18),
            child: OneDivider.dotted(),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.look.textTheme.heading,
              ),
            ),
          ),
  );
}
