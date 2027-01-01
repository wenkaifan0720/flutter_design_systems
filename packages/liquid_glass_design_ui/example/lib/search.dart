import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A list of trees with its search in the bar at the foot, as an iPhone's apps have it: a field among the bar's buttons, or a round button
/// that the field comes out of. On an iPad and a Mac the search is at the end of the bar at the top, or on an iPad in its middle. While it is
/// used it shows the places to search in. It can stand under the page's title too, with suggestions and a kind of tree to search by. A tree opens a page of its own, and the
/// bars' buttons become that page's.
class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    this.brightness,
    this.button = false,
    this.onClose,
  });

  /// Whether the app was opened at the page's own address, `#/search`. It takes `?button`, `?title` or `?middle`, `stays`, `dark`, `rtl`,
  /// `big`, `calm` and `corners=62`, the radius of a screen's corners, which a browser doesn't know.
  static bool get addressed => Uri.base.fragment.startsWith('/search');

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// Whether the search is a round button at first, which the field comes out of.
  final bool button;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static final _asked = Uri.parse(Uri.base.fragment);
  static bool _says(String what) =>
      SearchPage.addressed && _asked.queryParameters.containsKey(what);

  late final Brightness _brightness = _says('dark')
      ? Brightness.dark
      : widget.brightness ?? Brightness.light;
  static final _corners = double.tryParse(
    SearchPage.addressed ? _asked.queryParameters['corners'] ?? '' : '',
  );
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context),
        dark = _brightness == Brightness.dark,
        page = dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    Widget host(Widget child) => MediaQuery(
      data:
          (_corners == null
                  ? media
                  : media.applyDisplayCornerRadii(
                      BorderRadius.circular(_corners!),
                    ))
              .copyWith(
                platformBrightness: _brightness,
                textScaler: _says('big') ? const TextScaler.linear(1.6) : null,
                disableAnimations: _says('calm') ? true : null,
              ),
      child: Directionality(
        textDirection: _says('rtl')
            ? TextDirection.rtl
            : Directionality.of(context),
        child: GlassHost(
          brightness: _brightness,
          pageColor: page,
          textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
          child: child,
        ),
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true):
            _focus.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _focus.requestFocus,
      },
      // A scope, so that the shortcuts still hear the keys once the field has let go of them.
      child: FocusScope(
        autofocus: true,
        child: host(
          Navigator(
            onGenerateRoute: (_) => GlassPageRoute<void>(
              builder: (_) => _Trees(
                color: page,
                focus: _focus,
                button: widget.button,
                onClose: widget.onClose,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Where the search is.
enum _Place { foot, button, title, middle }

// The list.
class _Trees extends StatefulWidget {
  const _Trees({
    required this.color,
    required this.focus,
    required this.button,
    this.onClose,
  });

  final Color color;
  final FocusNode focus;
  final bool button;
  final VoidCallback? onClose;

  @override
  State<_Trees> createState() => _TreesState();
}

class _TreesState extends State<_Trees> {
  static const _trees = [
    'Alder', 'Ash', 'Aspen', 'Beech', 'Birch', 'Cedar', 'Cherry', 'Chestnut', //
    'Cypress', 'Elder', 'Elm', 'Fir', 'Hazel', 'Holly', 'Hornbeam', 'Juniper',
    'Larch', 'Linden', 'Maple', 'Oak', 'Pine', 'Plane', 'Poplar', 'Rowan',
    'Spruce', 'Sycamore', 'Walnut', 'Willow', 'Yew', 'Zelkova',
  ];
  static const _evergreen = {
    'Cedar', 'Cypress', 'Fir', 'Holly', 'Juniper', 'Pine', 'Spruce', 'Yew', //
  };
  static const _needles = {
    'Cedar', 'Fir', 'Juniper', 'Larch', 'Pine', 'Spruce', 'Yew', //
  };
  static const _always = GlassSearchToken('Evergreen');

  final _scroll = ScrollController(), _typed = TextEditingController();
  late _Place _place = _SearchPageState._says('title')
      ? _Place.title
      : _SearchPageState._says('middle')
      ? _Place.middle
      : widget.button || _SearchPageState._says('button')
      ? _Place.button
      : _Place.foot;
  bool _green = false, _open = false;
  int _scope = 0;
  String _words = '';

  // Tried by a finger that has just come: words to search for, and what is no word.
  void _suggested(String words) {
    _typed.value = TextEditingValue(
      text: words,
      selection: TextSelection.collapsed(offset: words.length),
    );
    setState(() => _words = words);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _show(String tree) => Navigator.of(context).push(
    GlassPageRoute<void>(
      builder: (_) => _Tree(name: tree, color: widget.color),
    ),
  );

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) {
      final page = widget.color;
      final titled = _place == _Place.title,
          middle = _place == _Place.middle,
          desk = GlassDevice.of(context) == GlassDevice.desktop,
              // All of it at the top, its search last, and title and page stay where they are.
              wide =
              desk || MediaQuery.sizeOf(context).shortestSide >= 600,
          safe = MediaQuery.viewPaddingOf(context),
          keyboard = MediaQuery.viewInsetsOf(context).bottom,
          found = [
            for (final tree in _trees)
              if ((!_green || _evergreen.contains(tree)) &&
                  (_scope == 0 || _needles.contains(tree) == (_scope == 2)) &&
                  tree.toLowerCase().contains(_words.trim().toLowerCase()))
                tree,
          ];
      final filter = GlassButtonGroup(
            items: [
              GlassBarItem(
                icon: const _Icon(_Sign.lines),
                semanticLabel: _green ? 'All trees' : 'Evergreen only',
                onPressed: () => setState(() => _green = !_green),
              ),
            ],
          ),
          plant = GlassButtonGroup(
            items: [
              GlassBarItem(
                icon: const _Icon(_Sign.plus),
                semanticLabel: 'Plant a tree',
                onPressed: () {},
              ),
            ],
          ),
          search =
              (_place == _Place.button
              ? GlassToolbarSearch.button
              : GlassToolbarSearch.new)(
                controller: _typed,
                focusNode: widget.focus,
                onChanged: (words) => setState(() => _words = words),
                onOpenChanged: (open) => setState(() {
                  _open = open;
                  if (!open) _scope = 0;
                }),
                tokens: [if (_green && titled) _always],
                onTokenRemoved: (_) => setState(() => _green = false),
                scopes: const [Text('All'), Text('Leaves'), Text('Needles')],
                scope: _scope,
                onScopeChanged: (scope) => setState(() => _scope = scope),
              );
      return Stack(
        children: [
          Positioned.fill(
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Trees'),
                large: titled,
                shown: !_open || wide || titled || middle,
                search: titled || middle ? search : null,
                searchInMiddle: middle,
                searchStays: _SearchPageState._says('stays'),
                controller: _scroll,
                scrollEdgeColor: page,
                leading: [
                  if (widget.onClose != null)
                    GlassButtonGroup(
                      items: [GlassBarItem.back(onPressed: widget.onClose)],
                    ),
                ],
                trailing: [
                  if (!desk)
                    GlassButtonGroup(
                      items: [
                        GlassBarItem.menu(
                          icon: const _Icon(_Sign.dots),
                          semanticLabel: 'Where to search',
                          menu: [
                            for (final (place, name) in [
                              (_Place.foot, 'Search field'),
                              (_Place.button, 'Search button'),
                              (_Place.title, 'Search under the title'),
                              // A phone's bar has no middle for it.
                              if (wide) (_Place.middle, 'Search in the middle'),
                            ])
                              GlassMenuItem(
                                label: name,
                                checked: _place == place,
                                onPressed: () => setState(() => _place = place),
                              ),
                          ],
                        ),
                      ],
                    ),
                  if (wide) ...[filter, plant, if (!titled && !middle) search],
                ],
              ),
              builder: (context, top) => found.isEmpty
                  ? Padding(
                      padding: EdgeInsets.only(top: top, bottom: keyboard),
                      child: GlassEmptyState.search(text: _words),
                    )
                  : ListView(
                      controller: _scroll,
                      padding: EdgeInsets.only(
                        top: top + 10,
                        bottom: keyboard > 0
                            ? keyboard + (wide ? 20 : 66)
                            : safe.bottom + (wide ? 20 : 60),
                      ),
                      children: [
                        if (titled && _open && _words.isEmpty && !_green)
                          // A touch on them is none outside the field, which would end the search.
                          TextFieldTapRegion(
                            child: GlassListSection(
                              header: const Text('Suggested'),
                              children: [
                                GlassListRow(
                                  leading: _Icon(_Sign.lens, desk ? 16 : 24),
                                  title: const Text('Evergreen'),
                                  onTap: () => setState(() => _green = true),
                                ),
                                for (final words in const ['Elm', 'Oak'])
                                  GlassListRow(
                                    leading: _Icon(_Sign.lens, desk ? 16 : 24),
                                    title: Text(words),
                                    onTap: () => _suggested(words),
                                  ),
                              ],
                            ),
                          ),
                        GlassListSection(
                          children: [
                            for (final tree in found)
                              GlassListRow(
                                title: Text(tree),
                                accessory: GlassRowAccessory.chevron,
                                onTap: () => _show(tree),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
          if (!wide)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassToolbar(
                semanticLabel: 'Trees',
                children: [
                  filter,
                  if (_place != _Place.foot) const GlassBarSpacer(),
                  if (!titled && !middle) search,
                  plant,
                ],
              ),
            ),
        ],
      );
    },
  );
}

// One tree, and the page that changes it: Edit there is Done here.
class _Tree extends StatefulWidget {
  const _Tree({required this.name, required this.color, this.edits = false});

  final String name;
  final Color color;
  final bool edits;

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  bool _liked = false;

  void _edit() => Navigator.of(context).push(
    GlassPageRoute<void>(
      builder: (_) =>
          _Tree(name: widget.name, color: widget.color, edits: true),
    ),
  );

  @override
  Widget build(BuildContext context) {
    void back() => Navigator.pop(context);
    return ColoredBox(
      color: widget.color,
      child: Stack(
        children: [
          GlassBarRoom(
            bar: GlassNavigationBar(
              title: Text(widget.name),
              scrollEdgeColor: widget.color,
              leading: [
                GlassButtonGroup(items: [GlassBarItem.back(onPressed: back)]),
              ],
              trailing: [
                GlassButtonGroup(
                  items: [
                    if (!widget.edits)
                      GlassBarItem(
                        icon: const _Icon(_Sign.heart),
                        semanticLabel: 'Favourite',
                        selected: _liked,
                        onPressed: () => setState(() => _liked = !_liked),
                      ),
                    GlassBarItem(
                      label: Text(widget.edits ? 'Done' : 'Edit'),
                      tag: 'edit',
                      onPressed: widget.edits ? back : _edit,
                    ),
                  ],
                ),
              ],
            ),
            builder: (context, top) => ListView(
              padding: EdgeInsets.only(top: top + 10),
              children: [
                GlassListSection(
                  children: [
                    for (final (what, value) in const [
                      ('Height', '24 m'),
                      ('Planted', '1987'),
                      ('Last pruned', 'March'),
                    ])
                      GlassListRow(
                        title: Text(what),
                        additionalInfo: Text(value),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!widget.edits)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassToolbar(
                semanticLabel: widget.name,
                children: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(
                        icon: const _Icon(_Sign.bin),
                        semanticLabel: 'Fell',
                        onPressed: back,
                      ),
                    ],
                  ),
                  const GlassBarSpacer(),
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(
                        icon: const _Icon(_Sign.drop),
                        semanticLabel: 'Water',
                        onPressed: () {},
                      ),
                      GlassBarItem(
                        icon: const _Icon(_Sign.plus),
                        semanticLabel: 'Plant a tree',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The lens beside the page's name in the gallery's menu.
class SearchIcon extends StatelessWidget {
  const SearchIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CustomPaint(
      painter: _SignPainter(
        _Sign.lens,
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000),
      ),
    ),
  );
}

enum _Sign { dots, lines, plus, lens, heart, bin, drop }

class _Icon extends StatelessWidget {
  const _Icon(this.sign, [this.size = 24]);

  final _Sign sign;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _SignPainter(
      sign,
      IconTheme.of(context).color ?? const Color(0xFF000000),
    ),
  );
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final _Sign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide / 12
      ..strokeCap = StrokeCap.round;
    canvas.scale(size.shortestSide / 24);
    line.strokeWidth = 2;
    switch (sign) {
      case _Sign.lines:
        for (final (y, wide) in [(7.0, 9.0), (12.0, 6.0), (17.0, 3.0)]) {
          canvas.drawLine(Offset(12 - wide, y), Offset(12 + wide, y), line);
        }
      case _Sign.dots:
        for (final x in [5.0, 12.0, 19.0]) {
          canvas.drawCircle(Offset(x, 12), 1.8, Paint()..color = color);
        }
      case _Sign.plus:
        canvas
          ..drawLine(const Offset(12, 4), const Offset(12, 20), line)
          ..drawLine(const Offset(4, 12), const Offset(20, 12), line);
      case _Sign.lens:
        canvas
          ..drawCircle(const Offset(10.5, 10.5), 6.5, line)
          ..drawLine(const Offset(15.5, 15.5), const Offset(20, 20), line);
      case _Sign.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 20)
            ..cubicTo(3, 14, 2.5, 9.5, 4.5, 7)
            ..cubicTo(6.5, 4.5, 10.5, 5, 12, 8)
            ..cubicTo(13.5, 5, 17.5, 4.5, 19.5, 7)
            ..cubicTo(21.5, 9.5, 21, 14, 12, 20)
            ..close(),
          line..strokeJoin = StrokeJoin.round,
        );
      case _Sign.bin:
        canvas
          ..drawLine(const Offset(4, 6.5), const Offset(20, 6.5), line)
          ..drawLine(const Offset(9.5, 3.5), const Offset(14.5, 3.5), line)
          ..drawPath(
            Path()
              ..moveTo(6, 6.5)
              ..lineTo(7, 20.5)
              ..lineTo(17, 20.5)
              ..lineTo(18, 6.5),
            line..strokeJoin = StrokeJoin.round,
          );
      case _Sign.drop:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..cubicTo(15, 8, 18, 11, 18, 14.5)
            ..arcToPoint(
              const Offset(6, 14.5),
              radius: const Radius.circular(6),
            )
            ..cubicTo(6, 11, 9, 8, 12, 3)
            ..close(),
          line..strokeJoin = StrokeJoin.round,
        );
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}
