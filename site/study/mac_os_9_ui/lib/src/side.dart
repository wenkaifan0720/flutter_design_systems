part of '../stint_mac_os_9.dart';

/// A line of the list of places: a place, or one project or talk in it.
typedef _Node = ({Place place, String? id});

/// The studio's own window: its places with the projects and the talks in them,
/// and what is new in each.
class _PlaceList extends StatefulWidget {
  const _PlaceList();

  static const _newWidth = 52;

  static double widthOf(BuildContext context) =>
      // The columns, the scroll bar and the frame.
      context.px((_nameWidth(context) + _newWidth) * _enlarged(context) + 30);

  static double _enlarged(BuildContext context) =>
      StintTextSize.of(context) / context.look.pixelSize;

  /// As wide as the longest name needs under its triangle and its picture,
  /// within reason: a page takes what a window leaves it.
  static int _nameWidth(BuildContext context) {
    final crew = context.crew, c = crew.c;
    final longest = [
      for (final name in [
        for (final project in c.projects) c.projectName(project.id),
        for (final talk in crew.chats) crew.titleOf(talk),
      ])
        widthOfAll(context, [
          TextSpan(text: name),
        ], context.look.textTheme.list),
    ].reduce(math.max);
    return (longest / context.px(_enlarged(context)) + 66).ceil().clamp(
      130,
      190,
    );
  }

  @override
  State<_PlaceList> createState() => _PlaceListState();
}

class _PlaceListState extends State<_PlaceList> {
  static const _Node projects = (place: Place.projects, id: null);
  static const _Node chats = (place: Place.chats, id: null);

  late final tree = MacOs9TreeController<_Node>(
    roots: const [
      (place: Place.today, id: null),
      (place: Place.tasks, id: null),
      (place: Place.time, id: null),
      projects,
      chats,
      (place: Place.settings, id: null),
    ],
    childrenOf: (node) {
      final crew = context.crew;
      return switch (node) {
        projects => [
          for (final project in crew.c.projects)
            (place: Place.projects, id: project.id),
        ],
        chats => [
          for (final talk in crew.chats) (place: Place.chats, id: talk.id),
        ],
        _ => const [],
      };
    },
    expanded: const [projects, chats],
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = context.crew.c;
    final _Node now = (
      place: c.place,
      id: switch (c.place) {
        Place.projects => c.openedProject,
        Place.chats => c.openedChat == 'new' ? null : c.openedChat,
        _ => null,
      },
    );
    tree.refresh();
    if (!tree.isSelected(now)) tree.select(now);
  }

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  String _nameOf(_Node node) {
    final crew = context.crew, c = crew.c;
    return switch (node) {
      (place: Place.projects, :final id?) => c.projectName(id),
      (place: Place.chats, :final id?) => switch (crew.chatOf(id)) {
        final talk? => crew.titleOf(talk),
        null => '',
      },
      (:final place, id: _) => c.words.nameOf(place),
    };
  }

  /// How much is new there.
  String _newsOf(_Node node) {
    final crew = context.crew;
    final count = switch (node) {
      (place: Place.today, id: _) => crew.needs.length,
      (place: Place.projects, :final id?) => crew.roomOf(id).unread,
      (place: Place.chats, :final id?) => crew.chatOf(id)?.unread ?? 0,
      _ => 0,
    };
    return count > 0 ? crew.c.words.number(count) : '';
  }

  /// The picture of a line, which brings the line into sight once it is the open
  /// one: in a low window the chats begin under the window's edge.
  Widget _markOf(_Node node) => StintOpenRow(
    open: tree.isSelected(node),
    child: switch (node) {
      (place: Place.projects, :final id?) => _Folder(id, large: false),
      (place: Place.chats, :final id?) => switch (context.crew.chatOf(id)) {
        Talk(:final only?) => _Face(only, size: 16, named: false),
        _ => const _Picture(_people),
      },
      (:final place, id: _) => _Picture(_pictureOf(place)),
    },
  );

  void _open(_Node node) {
    final host = context.host;
    switch (node) {
      case (place: Place.projects, :final id?):
        host.openRoom(id);
      case (place: Place.chats, :final id?):
        host.openTalk(id);
      case (:final place, id: _):
        host.go(place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, frame = _Frame.of(context)!;
    return MacOs9Window(
      title: Text(w.workspace),
      // The page is the one in use; this one only leads to it.
      isActive: false,
      place: frame.place,
      onPlaceChanged: frame.onPlaced,
      isCollapsed: frame.collapsed,
      onCollapsedChanged: frame.onCollapsed,
      minSize: frame.least,
      zoomLabel: w.zoom,
      child: MacOs9Table<_Node>.tree(
        hasFrame: false,
        semanticLabel: w.workspace,
        controller: tree,
        columns: [
          MacOs9TableColumn(
            label: w.name,
            textOf: _nameOf,
            width: _PlaceList._nameWidth(context),
          ),
          MacOs9TableColumn(
            label: w.isNew,
            textOf: _newsOf,
            width: _PlaceList._newWidth,
          ),
        ],
        iconOf: _markOf,
        onSelected: (chosen) {
          if (chosen.firstOrNull case final node?) _open(node);
        },
        onActivate: _open,
      ),
    );
  }
}
