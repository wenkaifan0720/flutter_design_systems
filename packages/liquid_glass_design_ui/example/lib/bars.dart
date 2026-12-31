import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// Opens a screen of bars over the page: a navigation bar whose large title goes up with what scrolls, and a toolbar. Its back
/// button closes it.
void openBars(BuildContext context, Brightness? brightness, bool clear) {
  final overlay = Overlay.maybeOf(context) ?? _overlayBelow(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    // A navigator of its own, for the alert it shows.
    builder: (context) => Navigator(
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (context, _, _) =>
            _Bars(brightness: brightness, clear: clear, onClose: entry.remove),
      ),
    ),
  );
  overlay?.insert(entry);
}

// The page's overlay lies under the one who asks.
OverlayState? _overlayBelow(BuildContext context) {
  OverlayState? found;
  void look(Element e) {
    if (found != null) return;
    if (e is StatefulElement && e.state is OverlayState) {
      found = e.state as OverlayState;
      return;
    }
    e.visitChildElements(look);
  }

  context.visitChildElements(look);
  return found;
}

/// The mark of the bars screen in a menu: a capsule with two buttons in it.
class BarsIcon extends StatelessWidget {
  const BarsIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CustomPaint(
      painter: _Mark(
        _Shape.bar,
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000),
      ),
    ),
  );
}

enum _Shape { bar, dots, plus, star, bin, pen }

class _Mark extends CustomPainter {
  const _Mark(this.shape, this.color);

  final _Shape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, c = size.center(Offset.zero);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s / 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (shape) {
      case _Shape.bar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c, width: s * .9, height: s * .46),
            Radius.circular(s * .23),
          ),
          line,
        );
        for (final dx in [-.18, .18]) {
          canvas.drawCircle(c + Offset(dx * s, 0), s * .07, fill);
        }
      case _Shape.dots:
        for (final dx in [-.3, 0, .3]) {
          canvas.drawCircle(c + Offset(dx * s, 0), s * .08, fill);
        }
      case _Shape.plus:
        canvas
          ..drawLine(c - Offset(s * .36, 0), c + Offset(s * .36, 0), line)
          ..drawLine(c - Offset(0, s * .36), c + Offset(0, s * .36), line);
      case _Shape.star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final r = (i.isEven ? .42 : .18) * s,
              a = -math.pi / 2 + i * math.pi / 5,
              p = c + Offset(math.cos(a) * r, math.sin(a) * r);
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path..close(), line);
      case _Shape.bin:
        canvas
          ..drawLine(
            c + Offset(-.38 * s, -.26 * s),
            c + Offset(.38 * s, -.26 * s),
            line,
          )
          ..drawLine(
            c + Offset(-.12 * s, -.38 * s),
            c + Offset(.12 * s, -.38 * s),
            line,
          )
          ..drawRRect(
            RRect.fromLTRBR(
              c.dx - .27 * s,
              c.dy - .26 * s,
              c.dx + .27 * s,
              c.dy + .42 * s,
              Radius.circular(s * .06),
            ),
            line,
          );
      case _Shape.pen:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(
              c.dx - .4 * s,
              c.dy - .3 * s,
              c.dx + .3 * s,
              c.dy + .4 * s,
              Radius.circular(s * .1),
            ),
            line,
          )
          ..drawLine(
            c + Offset(-.05 * s, .05 * s),
            c + Offset(.42 * s, -.42 * s),
            line,
          );
    }
  }

  @override
  bool shouldRepaint(_Mark old) => old.shape != shape || old.color != color;
}

class _Icon extends StatelessWidget {
  const _Icon(this.shape);

  final _Shape shape;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: MediaQuery.textScalerOf(context).scale(theme.size ?? 24),
      child: CustomPaint(
        painter: _Mark(shape, theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

/// Selection with no handles of its own, the menu left to the region's contextMenuBuilder.
class MenuOnly extends EmptyTextSelectionControls
    with TextSelectionHandleControls {}

/// One for every page.
final menuOnly = MenuOnly();

class _Bars extends StatefulWidget {
  const _Bars({
    required this.brightness,
    required this.clear,
    required this.onClose,
  });

  final Brightness? brightness;
  final bool clear;
  final VoidCallback onClose;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  final _scroll = ScrollController(), _pager = PageController();
  // The places listed, each a number; the first six are always there to come back to.
  var _places = [1, 2, 3, 4, 5, 6], _next = 7, _page = 0, _pageOfList = 0;
  var _liked = false, _removing = false, _shelf = 0, _news = false;
  final _flagged = <int>{};

  bool get _added => _places.length > 6;

  // Six places to a page of the list.
  static const _perPage = 6;
  int get _pageCount => (_places.length + _perPage - 1) ~/ _perPage;

  // Where the shelf shown lies, from the first.
  List<String> get _path => switch (_shelf) {
    1 => ['Places', 'Liked'],
    2 => ['Places', 'Trips', 'Coast'],
    3 => ['Places', 'Trips', 'Mountains'],
    _ => ['Places'],
  };

  void _toPage(int page) {
    setState(() => _pageOfList = page);
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _add() => setState(() => _places = [..._places, _next++]);

  void _removeLast() =>
      setState(() => _places = _places.sublist(0, _places.length - 1));

  // Pulled down: a new place comes in at the top a moment later.
  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    // A banner over the list says so, until it is closed.
    if (!mounted) return;
    setState(() {
      _places = [_next++, ..._places];
      _news = true;
    });
  }

  // An alert in the middle of the screen: it asks before the places added are cleared.
  void _clear() => showGlassAlert(
    context,
    title: 'Clear the list?',
    message: 'The places you added are removed.',
    brightness: widget.brightness,
    actions: [
      GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
      GlassAlertAction(
        label: 'Clear',
        isDestructiveAction: true,
        onPressed: () => setState(() => _places = [1, 2, 3, 4, 5, 6]),
      ),
    ],
  );

  @override
  void dispose() {
    _scroll.dispose();
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    final kind = widget.clear ? GlassKind.clear : GlassKind.regular,
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final page = dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    GlassBarItem item(_Shape shape, String name, VoidCallback? onPressed) =>
        GlassBarItem(
          icon: _Icon(shape),
          semanticLabel: name,
          onPressed: onPressed,
        );
    final photos = [
      'assets/meadow.jpg',
      'assets/cliffs.jpg',
      'assets/night.jpg',
    ];
    // Under the split view, whose padding makes room for the sidebar beside the page.
    final detail = Builder(
      builder: (context) =>
          _listPage(context, dark, kind, ink, page, item, photos),
    );
    // On an iPad a sidebar lists the shelves beside the page; on a phone, where the split view would stack them, the page is alone.
    if (MediaQuery.sizeOf(context).width < 600) return detail;
    return GlassSplitView(
      sidebar: GlassSidebar<int>(
        title: const Text('Shelves'),
        value: _shelf,
        onChanged: (shelf) => setState(() => _shelf = shelf),
        brightness: widget.brightness,
        sections: [
          GlassSidebarSection(
            items: [
              GlassSidebarItem(
                value: 0,
                icon: const _Icon(_Shape.bar),
                label: const Text('Places'),
              ),
              GlassSidebarItem(
                value: 1,
                icon: const _Icon(_Shape.star),
                label: const Text('Liked'),
              ),
            ],
          ),
          GlassSidebarSection(
            title: const Text('Trips'),
            items: [
              GlassSidebarItem(
                value: 2,
                icon: const _Icon(_Shape.pen),
                label: const Text('Coast'),
              ),
              GlassSidebarItem(
                value: 3,
                icon: const _Icon(_Shape.pen),
                label: const Text('Mountains'),
              ),
            ],
          ),
        ],
      ),
      detail: detail,
    );
  }

  Widget _listPage(
    BuildContext context,
    bool dark,
    GlassKind kind,
    Color ink,
    Color page,
    GlassBarItem Function(_Shape, String, VoidCallback?) item,
    List<String> photos,
  ) {
    final listPage = math.min(_pageOfList, _pageCount - 1),
        shown = _places.sublist(
          listPage * _perPage,
          math.min(_places.length, (listPage + 1) * _perPage),
        );
    return DefaultTextStyle.merge(
      style: TextStyle(color: ink, shadows: const []),
      child: ColoredBox(
        color: page,
        child: Stack(
          children: [
            // Pulled down, the list brings in a new place.
            GlassRefreshControl(
              edgeOffset:
                  MediaQuery.paddingOf(context).top + GlassBarPlace.top.height,
              brightness: widget.brightness,
              onRefresh: _refresh,
              child: ListView.builder(
                controller: _scroll,
                physics: const GlassBouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: MediaQuery.paddingOf(context).copyWith(
                  top: MediaQuery.paddingOf(context).top + 116,
                  bottom: 120,
                ),
                itemCount: 1 + 2 * shown.length + (_pageCount > 1 ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      children: [
                        _heading(),
                        GlassBanner(
                          visible: _news,
                          brightness: widget.brightness,
                          message: Text('Place ${_next - 1} came in.'),
                          actionLabel: const Text('Like it'),
                          onAction: () => setState(() {
                            _liked = true;
                            _news = false;
                          }),
                          onClose: () => setState(() => _news = false),
                        ),
                        _pages(photos),
                      ],
                    );
                  }
                  // The pages of the list, at its foot.
                  if (i > 2 * shown.length) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Center(
                        child: GlassPagination(
                          index: listPage,
                          count: _pageCount,
                          brightness: widget.brightness,
                          semanticLabel: 'Pages of places',
                          onChanged: _toPage,
                        ),
                      ),
                    );
                  }
                  final place = shown[(i - 1) ~/ 2];
                  return (i - 1).isEven
                      ? _photo(place, photos)
                      : _caption(place);
                },
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GlassNavigationBar(
                // The shelf shown; the path over the list says where it lies.
                title: Text(_path.last),
                large: true,
                controller: _scroll,
                scrollEdgeColor: page,
                brightness: widget.brightness,
                leading: [
                  GlassButtonGroup(
                    kind: kind,
                    brightness: widget.brightness,
                    items: [GlassBarItem.back(onPressed: widget.onClose)],
                  ),
                ],
                trailing: [
                  GlassButtonGroup(
                    kind: kind,
                    brightness: widget.brightness,
                    items: [
                      item(
                        _Shape.star,
                        _liked ? 'Liked' : 'Like',
                        () => setState(() => _liked = !_liked),
                      ),
                      item(
                        _Shape.dots,
                        'Clear the list',
                        _added ? _clear : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassToolbar(
                semanticLabel: 'Places',
                children: [
                  // A confirmation dialog that comes out of the button that asked.
                  GlassConfirmationDialog(
                    open: _removing,
                    onOpenChanged: (open) => setState(() => _removing = open),
                    title: 'Remove the last place?',
                    brightness: widget.brightness,
                    actions: [
                      GlassAlertAction(
                        label: 'Remove',
                        isDestructiveAction: true,
                        onPressed: _removeLast,
                      ),
                      GlassAlertAction(
                        label: 'Cancel',
                        cancel: true,
                        onPressed: () {},
                      ),
                    ],
                    child: GlassButtonGroup(
                      kind: kind,
                      brightness: widget.brightness,
                      items: [
                        item(
                          _Shape.bin,
                          'Remove a place',
                          _added
                              ? () => setState(() => _removing = true)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const GlassBarSpacer(),
                  GlassBarStatus(
                    kind: kind,
                    brightness: widget.brightness,
                    child: Text('${_places.length} places'),
                  ),
                  const GlassBarSpacer(),
                  GlassButtonGroup(
                    kind: kind,
                    brightness: widget.brightness,
                    items: [item(_Shape.plus, 'Add a place', _add)],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Over the list: where the shelf lies (on a shelf other than the first, chosen in the sidebar), and a split button that shuffles the
  // places, with the ways to sort them behind its arrow.
  Widget _heading() => Padding(
    padding: GlassListSection.marginOf(context).copyWith(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: _shelf == 0
              ? const SizedBox.shrink()
              : GlassBreadcrumb(
                  items: _path,
                  brightness: widget.brightness,
                  semanticLabel: 'Where this shelf lies',
                  onSelected: (i) => setState(() => _shelf = i == 0 ? 0 : 2),
                ),
        ),
        GlassSplitButton(
          label: const Text('Shuffle'),
          onPressed: () => setState(() => _places = [..._places]..shuffle()),
          brightness: widget.brightness,
          items: [
            GlassMenuItem(
              label: 'Sort by number',
              onPressed: () => setState(() => _places = [..._places]..sort()),
            ),
            GlassMenuItem(
              label: 'Newest first',
              onPressed: () =>
                  setState(() => _places = [..._places]..sort((a, b) => b - a)),
            ),
          ],
        ),
      ],
    ),
  );

  // The three photographs side by side, a page each, with dots over them.
  Widget _pages(List<String> photos) => Padding(
    padding: GlassListSection.marginOf(context).copyWith(top: 6, bottom: 18),
    child: GlassClipRSuperellipse(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 200,
        child: Stack(
          children: [
            PageView(
              controller: _pager,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                for (final photo in photos)
                  Image.asset(
                    photo,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: Center(
                child: GlassPageDots(
                  count: photos.length,
                  index: _page,
                  semanticLabel: 'Photographs',
                  onChanged: (page) => _pager.animateToPage(
                    page,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // A finger that rests on a photograph lifts it, with a menu.
  Widget _photo(int place, List<String> photos) => Padding(
    padding: GlassListSection.marginOf(context).copyWith(top: 6, bottom: 6),
    child: GlassContextMenu(
      brightness: widget.brightness,
      semanticLabel: 'Photograph $place',
      previewShape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      items: [
        GlassMenuItem(
          label: _liked ? 'Unlike' : 'Like',
          icon: const _Icon(_Shape.star),
          onPressed: () => setState(() => _liked = !_liked),
        ),
        GlassMenuItem.submenu(
          label: 'Move to',
          icon: const _Icon(_Shape.bar),
          items: [
            for (final album in ['Holidays', 'Family', 'Work'])
              GlassMenuItem(label: album, onPressed: () {}),
          ],
        ),
        const GlassMenuItem.divider(),
        GlassMenuItem(
          label: 'Remove',
          icon: const _Icon(_Shape.bin),
          isDestructiveAction: true,
          onPressed: _added ? _removeLast : null,
        ),
      ],
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Image.asset(
          photos[place % 3],
          height: 240,
          fit: BoxFit.cover,
          semanticLabel: 'Photograph $place',
        ),
      ),
    ),
  );

  // Its words, with actions behind them: a swipe toward the start flags or removes the place, one toward the end stars it.
  Widget _caption(int place) => GlassSwipeRow(
    brightness: widget.brightness,
    startActions: [
      GlassSwipeAction(
        label: _liked ? 'Unlike' : 'Like',
        icon: const _Icon(_Shape.star),
        color: const Color(0xFF0088FF),
        onPressed: () => setState(() => _liked = !_liked),
      ),
    ],
    endActions: [
      GlassSwipeAction(
        label: 'Remove',
        icon: const _Icon(_Shape.bin),
        isDestructiveAction: true,
        onPressed: () => setState(
          () => _places = [
            for (final p in _places)
              if (p != place) p,
          ],
        ),
      ),
      GlassSwipeAction(
        label: _flagged.contains(place) ? 'Unflag' : 'Flag',
        icon: const _Icon(_Shape.pen),
        color: const Color(0xFFFF8D28),
        onPressed: () => setState(
          () => _flagged.contains(place)
              ? _flagged.remove(place)
              : _flagged.add(place),
        ),
      ),
    ],
    // Its words can be selected, with the glass edit menu at the selection.
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
      child: SelectableRegion(
        selectionControls: menuOnly,
        contextMenuBuilder: (context, region) => GlassEditMenu.selectableRegion(
          selectableRegionState: region,
          brightness: widget.brightness,
        ),
        child: Text(
          'Place $place, seen on a walk${_flagged.contains(place) ? ', flagged' : ''}',
        ),
      ),
    ),
  );
}
