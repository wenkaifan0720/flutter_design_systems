part of '../stint_windows_95.dart';

/// A line of the tree of places: a place, or one project or talk in it.
typedef _Node = ({Place place, String? id});

/// The places of Stint at the side of its window, and the page beside them. The
/// line between them is pulled.
class _PlacesAndPage extends StatefulWidget {
  const _PlacesAndPage({required this.behind, required this.child});

  /// Whether a talk is in front of the page.
  final bool behind;
  final Widget child;

  @override
  State<_PlacesAndPage> createState() => _PlacesAndPageState();
}

class _PlacesAndPageState extends State<_PlacesAndPage> {
  /// How wide the tree was made.
  double? width;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = box.maxWidth;
      final tree = width ?? math.min(_PlaceTree.widthOf(context), room * 0.36);
      return Win95SplitView(
        semanticLabel: context.words.workspace,
        fraction: (tree / room).clamp(0, 1),
        onChanged: (fraction) => setState(() => width = fraction * room),
        minFirst: 110,
        minSecond: math.min(360, context.grid.round(room * 0.5).toDouble()),
        first: const StintSide(child: _PlaceTree()),
        second: ExcludeFocus(
          excluding: widget.behind,
          child: ExcludeSemantics(
            excluding: widget.behind,
            child: Semantics(container: true, child: widget.child),
          ),
        ),
      );
    },
  );
}

/// The studio's places with the projects and the talks in them, and how much is new
/// in each.
class _PlaceTree extends StatefulWidget {
  const _PlaceTree();

  /// As wide as the longest name needs, within reason: a page takes what the tree
  /// leaves it.
  static double widthOf(BuildContext context) {
    final crew = context.crew, c = crew.c;
    final bold = context.look.textTheme.title;
    final longest = [
      for (final (name, news) in [
        for (final project in c.projects)
          (c.projectName(project.id), crew.roomOf(project.id).unread),
        for (final talk in crew.chats) (crew.titleOf(talk), talk.unread),
      ])
        widthOfAll(context, [
          TextSpan(text: news > 0 ? '$name ($news)' : name),
        ], bold),
    ].fold(0.0, math.max);
    // The letters, the signs and the branches grow in whole steps.
    final large = context.kit.faceGrowth(context).round();
    return (longest + context.px(94 * large)).clamp(
      context.px(150 * large),
      context.px(260 * large),
    );
  }

  @override
  State<_PlaceTree> createState() => _PlaceTreeState();
}

class _PlaceTreeState extends State<_PlaceTree> {
  static const _Node projects = (place: Place.projects, id: null);
  static const _Node chats = (place: Place.chats, id: null);

  late final tree = Win95TreeController<_Node>(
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
  int? _newsOf(_Node node) {
    final crew = context.crew;
    final count = switch (node) {
      (place: Place.today, id: _) => crew.needs.length,
      (place: Place.projects, :final id?) => crew.roomOf(id).unread,
      (place: Place.chats, :final id?) => crew.chatOf(id)?.unread ?? 0,
      _ => 0,
    };
    return count > 0 ? count : null;
  }

  /// The picture of a line, which brings the line into sight once it is the open
  /// one: in a low window the chats begin under the window's edge.
  Widget _markOf(_Node node, {required bool expanded}) => StintOpenRow(
    open: tree.isSelected(node),
    child: Win95Picture(switch (node) {
      (place: Place.projects, id: null) when expanded => _Pictures.openFolder,
      (place: Place.chats, :final id?) => _talkPicture(context, id),
      (:final place, id: _) => _pictureOf(place),
    }),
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
  Widget build(BuildContext context) => Win95Tree<_Node>(
    semanticLabel: context.words.workspace,
    controller: tree,
    alwaysShowsSelection: true,
    labelOf: _nameOf,
    iconOf: _markOf,
    isBold: (node) => _newsOf(node) != null,
    countOf: _newsOf,
    onSelected: _open,
    onActivate: _open,
  );
}
