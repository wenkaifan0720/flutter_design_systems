part of '../stint_mac_os_9.dart';

/// The ground of the screen behind the windows, with the round corners of the
/// tubes of that time.
class _Screen extends StatelessWidget {
  const _Screen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MacOs9Paint(
    painter: (canvas) {
      final c = context.look.colors;
      canvas.rect(
        0,
        0,
        canvas.width,
        canvas.height,
        c.isDark ? c.desktop : const Color(0xFF9999CC),
      );
    },
    foregroundPainter: (canvas) {
      const black = Color(0xFF000000);
      for (final (y, width) in const [5, 3, 2, 1, 1].indexed) {
        for (final x in [0, canvas.width - width]) {
          canvas
            ..rect(x, y, width, 1, black)
            ..rect(x, canvas.height - 1 - y, width, 1, black);
        }
      }
    },
    child: child,
  );
}

/// The desk of a wide screen: the list of places, the page that was opened last
/// and a talk, each in a window, and the projects as folders beside them. The
/// talk's window lies over the page's; a press on either brings it to the front.
class _Desk extends StatefulWidget {
  const _Desk(this.host);

  final _WorkspaceState host;

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  _WorkspaceState get host => widget.host;
  StintController get c => host.c;

  /// The page behind a talk, and the talk behind a page: the controller keeps
  /// only the one in front.
  (Place, String?) page = (Place.today, null);
  String? talk;

  /// Where a window was put, once it was moved.
  Rect? listAt, pageAt, talkAt;

  bool get talking => c.place == Place.chats;

  void _toPage() => switch (page) {
    (Place.projects, final project?) => c.showProject(project),
    (final place, _) => c.navigate(place),
  };

  void _toTalk() {
    c.navigate(Place.chats);
    c.openChat(talk);
  }

  void _shutTalk() => setState(() {
    talk = null;
    talkAt = null;
    if (talking) _toPage();
  });

  @override
  Widget build(BuildContext context) {
    if (talking) {
      talk = c.openedChat ?? 'new';
    } else {
      page = (c.place, c.openedProject);
    }
    return LayoutBuilder(
      builder: (context, box) {
        final edge = context.px(8);
        final large = StintTextSize.of(context).clamp(1.0, 1.4);
        final desk = box.biggest;
        final folders = desk.width >= 1240
            ? (context.px(100) * large).floorToDouble()
            : 0.0;
        final list = math.max(_PlaceList.widthOf(context), 200.0 * large);
        // All of them together stand in the middle.
        final wide = math.min(
          1040.0 * large,
          desk.width - list - folders - 3 * edge,
        );
        final start = math.max(
          edge,
          ((desk.width - folders - list - wide - edge) / 2).floorToDouble(),
        );
        final height = desk.height - 2 * edge;
        final talkSize = Size(
          math.min(
            420 * StintTextSize.of(context).clamp(1.0, 1.5),
            desk.width - 2 * edge,
          ),
          math.min(620 * large, height - context.px(28)),
        );
        // In right-to-left text all of it is the other way round.
        Rect placed(double start, double top, double width, double height) =>
            Rect.fromLTWH(
              Directionality.of(context) == TextDirection.rtl
                  ? desk.width - start - width
                  : start,
              top,
              width,
              height,
            );
        final pageStart = start + list + edge;
        final listOpens = placed(
          start,
          edge,
          list,
          math.min(height, context.px(480 * large)),
        );
        final pageOpens = placed(pageStart, edge, wide, height);
        final talkOpens = placed(
          math.min(
            pageStart + wide + folders - talkSize.width,
            desk.width - edge - talkSize.width,
          ),
          desk.height - edge - talkSize.height,
          talkSize.width,
          talkSize.height,
        );
        return Stack(
          children: [
            // Notices stand in the middle of the page.
            for (final (edge, room) in [
              (RawKeepClearEdge.start, pageStart),
              (RawKeepClearEdge.end, desk.width - pageStart - wide),
            ])
              PositionedDirectional(
                start: edge == RawKeepClearEdge.start ? 0 : null,
                end: edge == RawKeepClearEdge.end ? 0 : null,
                top: 0,
                bottom: 0,
                width: room,
                child: IgnorePointer(
                  child: RawToasterKeepClear(
                    edge: edge,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            if (folders > 0)
              PositionedDirectional(
                end: context.px(4),
                top: context.px(12),
                bottom: 0,
                width: folders - context.px(4),
                child: const ExcludeSemantics(
                  child: ExcludeFocus(child: _DeskFolders()),
                ),
              ),
            _Placed(
              key: const ValueKey('places'),
              desk: desk,
              opens: listOpens,
              at: listAt,
              least: const Size(160, 160),
              onMoved: (at) => setState(() => listAt = at),
              // Tab goes through it in one piece.
              child: const StintGroup(child: _PlaceList()),
            ),
            _Placed(
              key: const ValueKey('page'),
              desk: desk,
              opens: pageOpens,
              at: pageAt,
              front: !talking,
              least: const Size(620, 320),
              onMoved: (at) => setState(() => pageAt = at),
              onFront: _toPage,
              child: StintPane.body(
                place: page.$1,
                child: host._pageOf(page.$1, page.$2),
              ),
            ),
            // A talk stays over the page, whichever is worked in.
            if (talk case final id?)
              _Placed(
                key: const ValueKey('talk'),
                desk: desk,
                opens: talkOpens,
                at: talkAt,
                front: talking,
                least: const Size(360, 320),
                onMoved: (at) => setState(() => talkAt = at),
                onFront: _toTalk,
                onClose: _shutTalk,
                // What is in it goes by the window's width, not the desk's.
                small: true,
                child: StintPane.side(
                  child: KeyedSubtree(
                    key: ValueKey(id),
                    child: switch (host.crew.chatOf(id)) {
                      final talk? => ChatPage(talk),
                      null => const NewChat(),
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A window where it was put on the desk.
class _Placed extends StatefulWidget {
  const _Placed({
    super.key,
    required this.desk,
    required this.opens,
    required this.at,
    this.front = true,
    required this.least,
    required this.onMoved,
    this.onFront,
    this.onClose,
    this.small = false,
    required this.child,
  });

  final Size desk;

  /// Where it opens, and where it was put since.
  final Rect opens;
  final Rect? at;

  final bool front, small;
  final Size least;
  final ValueChanged<Rect?> onMoved;
  final VoidCallback? onFront;
  final VoidCallback? onClose;
  final Widget child;

  @override
  State<_Placed> createState() => _PlacedState();
}

class _PlacedState extends State<_Placed> {
  bool collapsed = false;

  /// Where it was before it became as large as the desk.
  Rect? before;

  /// [at], with its title still in reach.
  Rect _kept(Rect at) {
    final desk = widget.desk;
    final width = math.min(at.width, desk.width),
        height = math.min(at.height, desk.height);
    return Rect.fromLTWH(
      at.left.clamp(120 - width, desk.width - 120).roundToDouble(),
      at.top.clamp(0, math.max(0, desk.height - 40)).roundToDouble(),
      width.roundToDouble(),
      height.roundToDouble(),
    );
  }

  void _zoom() {
    final full = (Offset.zero & widget.desk).deflate(context.px(4));
    final at = _kept(widget.at ?? widget.opens);
    if (at == _kept(full)) {
      widget.onMoved(before);
    } else {
      before = at;
      widget.onMoved(full);
    }
  }

  @override
  Widget build(BuildContext context) {
    final at = _kept(widget.at ?? widget.opens), front = widget.front;
    Widget window = _Frame(
      active: front,
      place: at,
      collapsed: collapsed,
      least: widget.least,
      onPlaced: (at) => widget.onMoved(_kept(at)),
      onFront: widget.onFront ?? () {},
      onZoom: _zoom,
      onCollapsed: (value) => setState(() => collapsed = value),
      onClose: widget.onClose,
      child: widget.child,
    );
    if (widget.small) {
      window = MediaQuery(
        data: MediaQuery.of(context).copyWith(size: at.size),
        child: window,
      );
    }
    return Positioned(
      left: at.left,
      top: at.top,
      width: at.width,
      height: at.height,
      // The window in front is the one Tab and a screen reader are in: the list
      // and the menu bar name the others.
      child: ExcludeFocus(
        excluding: !front,
        child: ExcludeSemantics(
          excluding: !front,
          // What a page's own navigator hides from a screen reader ends at its
          // window.
          child: Semantics(
            container: true,
            child: Align(alignment: Alignment.topLeft, child: window),
          ),
        ),
      ),
    );
  }
}

/// The projects as folders on the desk. They are in the list of places too, so a
/// screen reader and the keys have them from there.
class _DeskFolders extends StatelessWidget {
  const _DeskFolders();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    return Column(
      spacing: context.px(14),
      children: [
        for (final project in c.projects)
          Flexible(
            child: _DeskIcon(
              label: c.projectName(project.id),
              picture: _Folder(project.id),
              selected: c.openedProject == project.id,
              onPressed: () => context.host.openRoom(project.id),
            ),
          ),
      ],
    );
  }
}

/// A picture on the desk with its name under it.
class _DeskIcon extends StatelessWidget {
  const _DeskIcon({
    required this.label,
    this.spoken,
    required this.picture,
    required this.selected,
    required this.onPressed,
  });

  final String label;

  /// What a screen reader says, where that is more than its name.
  final String? spoken;
  final Widget picture;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: selected,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: spoken ?? label,
        mouseCursor: SystemMouseCursors.basic,
        child: const SizedBox.shrink(),
        builder: (context, states, _) {
          final t = context.look.textTheme, c = context.look.colors;
          final on = selected || states.contains(WidgetState.pressed);
          return ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: context.px(2),
              children: [
                picture,
                MacOs9Paint(
                  painter: (canvas) {
                    canvas.rect(
                      0,
                      0,
                      canvas.width,
                      canvas.height,
                      on ? c.text : c.face,
                    );
                    if (states.contains(WidgetState.focused)) {
                      canvas.outline(
                        0,
                        0,
                        canvas.width,
                        canvas.height,
                        c.focus,
                      );
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.px(3)),
                    child: KitText(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(
                        color: on ? c.shades[c.isDark ? 0 : 15] : c.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
