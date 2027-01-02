import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'catalogue.dart';
import 'guides.dart';
import 'bars.dart';
import 'fields.dart';
import 'find.dart';
import 'charts.dart';
import 'members.dart';
import 'people.dart';
import 'previews.dart';
import 'search.dart';
import 'styles.dart';
import 'glass_words.dart';
import 'joins.dart';
import 'merging.dart';
import 'more.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  // In a browser a secondary click is the page's: it opens the parts' own menus, not the browser's.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  // Brings the keys every app has: Tab, the arrows, Escape.
  runApp(
    WidgetsApp(
      title: 'Liquid glass',
      color: const Color(0xFF0088FF),
      debugShowCheckedModeBanner: false,
      // At a phone's size the page presents as an iPhone wherever it runs, as an app on the look does: nothing answers a pointer passing
      // over a part, hover cards included. Wider, it keeps the platform it runs on.
      builder: (context, _) => const PhoneAsIPhone(child: Demo()),
    ),
  );
}

/// Presents [child] as an iPhone where the window is a phone's size, its shorter side under 600, wherever it runs; wider, as the platform
/// it runs on.
class PhoneAsIPhone extends StatelessWidget {
  const PhoneAsIPhone({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RawPlatformScope(
    platform: MediaQuery.sizeOf(context).shortestSide < 600
        ? TargetPlatform.iOS
        : defaultTargetPlatform,
    child: child,
  );
}

class Demo extends StatefulWidget {
  const Demo({super.key});
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  static final _tabBar = [
    for (final (mark, label) in const [
      (_Mark.home, 'Today'),
      (_Mark.grid, 'Places'),
      (_Mark.drop, 'Glass'),
      (_Mark.person, 'You'),
    ])
      GlassTab(label: label, icon: _Icon(mark)),
  ];

  GlassKind _kind = GlassKind.regular;
  late Brightness _brightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;
  int _tab = 0;
  bool _open = false,
      _told = false,
      _about = false,
      _photos = false,
      _fields = false,
      _charts = false,
      _guides = false,
      _parts = Catalogue.addressed,
      _styles = StylesPage.addressed,
      _search = SearchPage.addressed,
      _find = FindPage.addressed,
      _members = MembersPage.addressed,
      _previews = PreviewsPage.addressed,
      _words = GlassWordsPage.addressed,
      _joins = JoinsPage.addressed,
      _merging = MergingPage.addressed,
      _eight = MorePage.addressed;
  bool _people = false;

  // The style of the gallery's glass: the link's `glass`, or Apple's.
  GlassStyle _style = askedGlassStyle() ?? GlassStyle.standard;

  // A one-time code on a sheet of its own: 482913 is right.
  bool _asking = false, _right = false;
  String? _wrong;
  void _ask() => setState(() {
    _asking = true;
    _right = false;
    _wrong = null;
  });
  void _check(String code) => setState(() {
    _right = code == '482913';
    _wrong = _right ? null : 'That code is not right. Try again.';
  });
  // The walks shown on the sheet, by their length in kilometres.
  // The kinds of photograph to show; all when none is chosen.
  final _kinds = <String>{};
  RawRangeValues _length = const RawRangeValues(2, 9);

  Offset? _lens, _drop;
  bool _warm = false;
  double _dusk = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final name in _Article.photos) {
      precacheImage(AssetImage('assets/$name.jpg'), context);
    }
  }

  bool get _dark => _brightness == Brightness.dark;
  bool get _clear => _kind == GlassKind.clear;

  // What lies on clear glass is white in the light too, over the photographs.
  Brightness get _over => _clear ? Brightness.dark : _brightness;

  // How far the page is dark (dx) and its glass clear (dy), 0 to 1: colours go from one to the other with the glass.
  Offset _mix = Offset.zero;

  static Color _between(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  // On glass that is always regular.
  Color get _plain =>
      _between(const Color(0xFF111114), const Color(0xFFFFFFFF), _mix.dx);

  // Clear glass has no tone of its own: it sits over photos, with light labels.
  Color get _ink => _between(_plain, const Color(0xFFFFFFFF), _mix.dy);

  Widget _glass({
    required Widget child,
    GlassShape shape = const GlassShape.capsule(),
    Color? tint,
    GlassTouch? touch = const GlassTouch(),
    bool shown = true,
  }) => Glass(
    kind: _kind,
    shape: shape,
    brightness: _over,
    tint: tint,
    touch: touch,
    shown: shown,
    child: child,
  );

  Widget _button(
    String label,
    _Mark mark,
    VoidCallback onTap, {
    Color? tint,
    bool shown = true,
  }) => GlassButton.round(
    onPressed: onTap,
    diameter: 48,
    kind: _kind,
    brightness: _over,
    tint: tint,
    shown: shown,
    semanticLabel: label,
    icon: AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: SizedBox.square(
        key: ValueKey(mark),
        dimension: 48,
        child: CustomPaint(
          painter: _MarkPainter(
            mark,
            tint == null ? _ink : const Color(0xFFFFFFFF),
          ),
        ),
      ),
    ),
  );

  // Opens its menu after a tap, or while the finger still holds it. On a wide screen it has the sizes of an iPad's.
  Widget _more() => GlassMenu(
    semanticLabel: 'Options',
    kind: _kind,
    brightness: _over,
    items: [
      GlassMenuItem(
        label: _dark ? 'Light' : 'Dark',
        icon: _MenuIcon(_dark ? _Mark.sun : _Mark.moon),
        onPressed: _flip,
      ),
      GlassMenuItem(
        label: _clear ? 'Regular glass' : 'Clear glass',
        icon: const _MenuIcon(_Mark.drop),
        onPressed: _swap,
      ),
      GlassMenuItem(
        label: _open ? 'Fewer buttons' : 'More buttons',
        icon: _MenuIcon(_open ? _Mark.close : _Mark.plus),
        onPressed: _toggle,
      ),
      GlassMenuItem(
        label: 'Enter a code',
        icon: const _MenuIcon(_Mark.person),
        onPressed: _ask,
      ),
      GlassMenuItem(
        label: 'Bars',
        icon: const BarsIcon(),
        onPressed: () => openBars(context, _brightness, _clear),
      ),
      GlassMenuItem(
        label: 'About this page',
        icon: const _MenuIcon(_Mark.grid),
        onPressed: () => setState(() => _about = true),
      ),
      GlassMenuItem(
        label: 'Fields',
        icon: const _MenuIcon(_Mark.grid),
        onPressed: () => setState(() => _fields = true),
      ),
      GlassMenuItem(
        label: 'Search',
        icon: const SearchIcon(),
        onPressed: () => setState(() => _search = true),
      ),
      GlassMenuItem(
        label: 'Find on a page',
        icon: const FindIcon(),
        onPressed: () => setState(() => _find = true),
      ),
      GlassMenuItem(
        label: 'Members, by letter',
        icon: const MembersIcon(),
        onPressed: () => setState(() => _members = true),
      ),
      GlassMenuItem(
        label: 'Hold something',
        icon: const PreviewsIcon(),
        onPressed: () => setState(() => _previews = true),
      ),
      GlassMenuItem(
        label: 'Charts',
        icon: const ChartsIcon(),
        onPressed: () => setState(() => _charts = true),
      ),
      GlassMenuItem(
        label: 'People and messages',
        icon: const PeopleIcon(),
        onPressed: () => setState(() => _people = true),
      ),
      GlassMenuItem(
        label: 'Eight tabs',
        icon: const MoreIcon(),
        onPressed: () => setState(() => _eight = true),
      ),
      GlassMenuItem(
        label: 'All parts',
        icon: const _MenuIcon(_Mark.grid),
        onPressed: () => setState(() => _parts = true),
      ),
      GlassMenuItem(
        label: 'Glass styles',
        icon: const _MenuIcon(_Mark.drop),
        onPressed: () => setState(() => _styles = true),
      ),
      GlassMenuItem(
        label: 'Glass words',
        icon: const _MenuIcon(_Mark.drop),
        onPressed: () => setState(() => _words = true),
      ),
      GlassMenuItem(
        label: 'Glass that merges',
        icon: const _MenuIcon(_Mark.drop),
        onPressed: () => setState(() => _merging = true),
      ),
      GlassMenuItem(
        label: 'Rating and tour',
        icon: const _MenuIcon(_Mark.grid),
        onPressed: () => setState(() => _guides = true),
      ),
    ],
    child: SizedBox.square(
      dimension: 48,
      child: CustomPaint(painter: _MarkPainter(_Mark.dots, _ink)),
    ),
  );

  Widget _segments(
    String label,
    List<String> names,
    int chosen,
    ValueChanged<int> onChosen,
  ) => Flexible(
    child: GlassSegmentedControl(
      value: chosen,
      onChanged: onChosen,
      semanticLabel: label,
      brightness: _over,
      children: {for (final (i, name) in names.indexed) i: Text(name)},
    ),
  );

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(end: Offset(_dark ? 1 : 0, _clear ? 1 : 0)),
    // As fast as the glass changes over, and as evenly.
    duration: const Duration(milliseconds: 490),
    curve: _dark ? const _Fade().flipped : const _Fade(),
    builder: (context, mix, _) {
      _mix = mix;
      if (_parts) {
        return Catalogue(
          brightness: _brightness,
          kind: _kind,
          style: _style,
          onClose: () => setState(() => _parts = false),
        );
      }
      if (_styles) {
        return StylesPage(
          brightness: _brightness,
          chosen: _style,
          onChosen: (style) => setState(() => _style = style),
          onClose: () => setState(() => _styles = false),
        );
      }
      if (_search) {
        return SearchPage(
          brightness: _brightness,
          onClose: () => setState(() => _search = false),
        );
      }
      if (_find) {
        return FindPage(
          brightness: _brightness,
          onClose: () => setState(() => _find = false),
        );
      }
      if (_members) {
        return MembersPage(
          brightness: _brightness,
          onClose: () => setState(() => _members = false),
        );
      }
      if (_previews) {
        return PreviewsPage(
          brightness: _brightness,
          onClose: () => setState(() => _previews = false),
        );
      }
      if (_words) {
        return GlassWordsPage(
          brightness: _brightness,
          style: _style,
          onClose: () => setState(() => _words = false),
        );
      }
      if (_merging) {
        return MergingPage(
          brightness: _brightness,
          style: _style,
          onClose: () => setState(() => _merging = false),
        );
      }
      if (_eight) {
        return MorePage(
          brightness: _brightness,
          onClose: () => setState(() => _eight = false),
        );
      }
      if (_joins) {
        return JoinsPage(
          brightness: _brightness,
          style: _style,
          onClose: () => setState(() => _joins = false),
        );
      }
      if (_fields) {
        // It has the keyboard from the start, before the small screen on it can ask for it.
        return Focus(
          autofocus: true,
          skipTraversal: true,
          includeSemantics: false,
          child: FieldsPage(
            brightness: _brightness,
            kind: _kind,
            onClose: () => setState(() => _fields = false),
          ),
        );
      }
      if (_charts) {
        return ChartsPage(
          brightness: _brightness,
          kind: _kind,
          onClose: () => setState(() => _charts = false),
        );
      }
      if (_people) {
        return PeoplePage(
          brightness: _brightness,
          kind: _kind,
          onClose: () => setState(() => _people = false),
        );
      }
      if (_guides) {
        return Guides(
          brightness: _brightness,
          onClose: () => setState(() => _guides = false),
        );
      }
      return _screen(context);
    },
  );

  Widget _screen(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: 'Plex',
          fontSize: 16,
          height: 1.35,
          color: _ink,
          shadows: _mix.dy > 0
              ? [
                  Shadow(
                    blurRadius: 6,
                    color: Color.from(
                      alpha: .6 * _mix.dy,
                      red: 0,
                      green: 0,
                      blue: 0,
                    ),
                  ),
                ]
              : null,
        ),
        child: ScrollConfiguration(
          behavior: const GlassScrollBehavior().copyWith(
            scrollbars: false,
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: GlassScope(
            style: _style,
            child: Overlay.wrap(
              child: Builder(
                builder: (context) => LayoutBuilder(
                  builder: (context, box) {
                    final inset = MediaQuery.paddingOf(context),
                        w = box.maxWidth,
                        bar = math.min(w - 32, 640.0);
                    final pane = Size(math.min(w - 96, 300), 226);
                    final at =
                        _lens ??
                        Offset(
                          (w - pane.width) / 2,
                          math.min(box.maxHeight * .3, 420),
                        );
                    final drop =
                        _drop ??
                        Offset(
                          (w - pane.width) / 2,
                          math.min(box.maxHeight * .3, 420) + pane.height + 46,
                        );
                    // Toasts lie under the bar at the top, and the glass button comes out of it.
                    return GlassToaster(
                      key: _toasts,
                      brightness: _brightness,
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.fromLTRB(16, 76, 16, 16),
                      child: _codeSheet(
                        _sheet(
                          _photoSheet(
                            Stack(
                              children: [
                                Positioned.fill(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 490),
                                    switchOutCurve: const Threshold(0), // the old page stays whole under the new one
                                    layoutBuilder: (now, before) => Stack(
                                      fit: StackFit.expand,
                                      children: [...before, ?now],
                                    ),
                                    child: _Article(
                                      key: ValueKey(_clear),
                                      night: _mix.dx,
                                      photosOnly: _clear,
                                      dusk: _dusk,
                                      warm: _warm,
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: GlassGroup(
                                    spacing: 40,
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          left: at.dx,
                                          top: at.dy,
                                          child: _Drag(
                                            onMove: (by) =>
                                                setState(() => _lens = at + by),
                                            child: _glass(
                                              shape: const GlassShape.rounded(
                                                34,
                                              ),
                                              // As high as it was, or higher where the words are larger.
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  minWidth: pane.width,
                                                  maxWidth: pane.width,
                                                  minHeight: pane.height,
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    22,
                                                  ),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    // The words at the top, the controls at the bottom.
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      const Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        spacing: 6,
                                                        children: [
                                                          Text(
                                                            'Drag this pane',
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 21,
                                                            ),
                                                          ),
                                                          Text(
                                                            'Bring the drop close and they flow together.',
                                                          ),
                                                          SizedBox(height: 12),
                                                        ],
                                                      ),
                                                      Column(
                                                        children: [
                                                          MergeSemantics(
                                                            child: Row(
                                                              children: [
                                                                const Expanded(
                                                                  child: Text(
                                                                    'Warm light',
                                                                  ),
                                                                ),
                                                                GlassSwitch(
                                                                  value: _warm,
                                                                  onChanged: (x) =>
                                                                      setState(
                                                                        () => _warm =
                                                                            x,
                                                                      ),
                                                                  brightness:
                                                                      _clear
                                                                      ? Brightness
                                                                            .dark
                                                                      : _brightness,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 14,
                                                          ),
                                                          Row(
                                                            spacing: 8,
                                                            children: [
                                                              SizedBox.square(
                                                                dimension: 24,
                                                                child: CustomPaint(
                                                                  painter:
                                                                      _MarkPainter(
                                                                        _Mark
                                                                            .sun,
                                                                        _ink,
                                                                      ),
                                                                ),
                                                              ),
                                                              Expanded(
                                                                child: GlassSlider(
                                                                  value: _dusk,
                                                                  onChanged: (x) =>
                                                                      setState(
                                                                        () => _dusk =
                                                                            x,
                                                                      ),
                                                                  semanticLabel:
                                                                      'Dusk',
                                                                  brightness:
                                                                      _clear
                                                                      ? Brightness
                                                                            .dark
                                                                      : _brightness,
                                                                ),
                                                              ),
                                                              SizedBox.square(
                                                                dimension: 24,
                                                                child: CustomPaint(
                                                                  painter:
                                                                      _MarkPainter(
                                                                        _Mark
                                                                            .moon,
                                                                        _ink,
                                                                      ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: drop.dx,
                                          top: drop.dy,
                                          child: _Drag(
                                            onMove: (by) => setState(
                                              () => _drop = drop + by,
                                            ),
                                            child: _glass(
                                              child: SizedBox.square(
                                                dimension: 72,
                                                child: CustomPaint(
                                                  painter: _MarkPainter(
                                                    _Mark.drop,
                                                    _ink,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: inset.top + 16,
                                  left: (w - bar) / 2,
                                  width: bar,
                                  child: Row(
                                    children: [
                                      GlassToastAnchor(
                                        tag: 'kind',
                                        child: _button(
                                          'Regular or clear glass',
                                          _Mark.drop,
                                          _swapTold,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: _title()),
                                      const SizedBox(width: 12),
                                      _more(),
                                    ],
                                  ),
                                ),
                                if (w >= 700)
                                  Positioned(
                                    top: inset.top + 78,
                                    left: 0,
                                    right: 0,
                                    child: Center(child: _strip()),
                                  ),
                                Positioned(
                                  bottom: inset.bottom + 20,
                                  left: (w - math.min(w - 32, 400)) / 2,
                                  width: math.min(w - 32, 400),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          // Opens a sheet of photographs, at half the height of the screen or all of it. Its word gets smaller where there is no room.
                                          Expanded(
                                            child: Align(
                                              alignment: AlignmentDirectional
                                                  .centerStart,
                                              child: GlassButton(
                                                onPressed: () => setState(
                                                  () => _photos = true,
                                                ),
                                                kind: _kind,
                                                brightness: _over,
                                                size: const GlassButtonSize(
                                                  text: 17,
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 18,
                                                    vertical: 13,
                                                  ),
                                                ),
                                                icon: SizedBox.square(
                                                  dimension: 22,
                                                  child: CustomPaint(
                                                    painter: _MarkPainter(
                                                      _Mark.grid,
                                                      _ink,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Photos',
                                                  style: TextStyle(color: _ink),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // More parts into three drops along the bar, towards the start, and takes them back.
                                          GlassFab(
                                            open: _open,
                                            onOpenChanged: (on) =>
                                                setState(() => _open = on),
                                            direction:
                                                Directionality.of(context) ==
                                                    TextDirection.rtl
                                                ? AxisDirection.right
                                                : AxisDirection.left,
                                            diameter: 48,
                                            kind: _kind,
                                            brightness: _over,
                                            tint: const Color(0xFF0A7AFF),
                                            semanticLabel: 'More',
                                            icon: SizedBox.square(
                                              dimension: 48,
                                              child: CustomPaint(
                                                painter: _MarkPainter(
                                                  _Mark.plus,
                                                  const Color(0xFFFFFFFF),
                                                ),
                                              ),
                                            ),
                                            openIcon: SizedBox.square(
                                              dimension: 48,
                                              child: CustomPaint(
                                                painter: _MarkPainter(
                                                  _Mark.close,
                                                  const Color(0xFFFFFFFF),
                                                ),
                                              ),
                                            ),
                                            actions: [
                                              for (final (mark, label)
                                                  in const [
                                                    (_Mark.person, 'You'),
                                                    (_Mark.grid, 'Places'),
                                                    (_Mark.home, 'Home'),
                                                  ])
                                                GlassFabAction(
                                                  label: label,
                                                  icon: SizedBox.square(
                                                    dimension: 48,
                                                    child: CustomPaint(
                                                      painter: _MarkPainter(
                                                        mark,
                                                        _ink,
                                                      ),
                                                    ),
                                                  ),
                                                  onPressed: () {},
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      _glass(
                                        touch: null,
                                        child: Container(
                                          height: 48,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            spacing: 10,
                                            children: [
                                              _segments(
                                                'Glass',
                                                const ['Regular', 'Clear'],
                                                _clear ? 1 : 0,
                                                (i) => setState(
                                                  () => _kind =
                                                      GlassKind.values[i],
                                                ),
                                              ),
                                              _segments(
                                                'Page',
                                                const ['Light', 'Dark'],
                                                _dark ? 1 : 0,
                                                (i) => setState(
                                                  () => _brightness = i == 1
                                                      ? Brightness.dark
                                                      : Brightness.light,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (w < 700) ...[
                                        const SizedBox(height: 14),
                                        GlassTabBar(
                                          tabs: _tabBar,
                                          index: _tab,
                                          onChanged: (i) =>
                                              setState(() => _tab = i),
                                          kind: _kind,
                                          brightness: _over,
                                          semanticLabel: 'Sections',
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // On a wide screen the tabs are a strip, as along the top of an iPad.
  Widget _strip() => GlassTabBar.strip(
    tabs: _tabBar,
    index: _tab,
    onChanged: (i) => setState(() => _tab = i),
    kind: _kind,
    brightness: _over,
    semanticLabel: 'Sections',
  );

  // Says a little more about the page in a popover.
  Widget _title() => GlassPopover(
    open: _told,
    onOpenChanged: (on) => setState(() => _told = on),
    brightness: _brightness,
    content: (context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Text(
        'Three walks, twelve photographs',
        style: TextStyle(color: _plain, shadows: const []),
      ),
    ),
    semanticLabel: 'About this walk',
    // A button, which the keyboard reaches.
    child: GlassButton(
      onPressed: () => setState(() => _told = !_told),
      kind: _kind,
      brightness: _over,
      size: const GlassButtonSize(text: 17, padding: EdgeInsets.zero),
      child: SizedBox(
        height: 48,
        child: Center(
          child: Text(
            'Field notes',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 17,
              color: _ink,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _codeSheet(Widget child) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    return GlassSheet(
      open: _asking,
      onOpenChanged: (on) => setState(() => _asking = on),
      brightness: _brightness,
      semanticLabel: 'Enter a code',
      content: (context) => DefaultTextStyle.merge(
        style: TextStyle(color: ink, shadows: const []),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter the code we sent you',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'It is 482913.',
                style: TextStyle(
                  fontSize: 15,
                  color: ink.withValues(alpha: _dark ? .76 : .65),
                ),
              ),
              const SizedBox(height: 24),
              GlassOtpField(
                brightness: _brightness,
                autofocus: true,
                verified: _right,
                errorText: _wrong,
                onCompleted: _check,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  onPressed: () => setState(() => _asking = false),
                  tint: const Color(0xFF0A7AFF),
                  brightness: _brightness,
                  size: GlassButtonSize.large,
                  child: Text(
                    _right ? 'Done' : 'Cancel',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: child,
    );
  }

  Widget _sheet(Widget child) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    return GlassSheet(
      open: _about,
      onOpenChanged: (on) => setState(() => _about = on),
      brightness: _brightness,
      content: (context) => DefaultTextStyle.merge(
        style: TextStyle(color: ink, shadows: const []),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About this page',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
              ),
              const SizedBox(height: 10),
              const Text(
                'A place to try the glass. Pull this sheet down to put it away, or push it up and feel it give.',
              ),
              const SizedBox(height: 22),
              for (final (what, where) in const [
                ('Popover', 'Tap the title'),
                ('Menu', 'Press the dots, slide to a row, let go'),
                ('Lens', 'Drag along the tabs'),
                ('Switch and slider', 'On the pane: tap, pull, throw'),
                ('Merging glass', 'Drag the drop to the pane'),
                (
                  'Sheet with a list',
                  'Photos: pull it up or down; at the top of the list, pull it away',
                ),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        what,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        where,
                        style: TextStyle(
                          fontSize: 15,
                          color: ink.withValues(alpha: _dark ? .76 : .65),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  onPressed: () => setState(() => _about = false),
                  tint: const Color(0xFF0A7AFF),
                  brightness: _brightness,
                  size: GlassButtonSize.large,
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: child,
    );
  }

  // Twelve photographs on a sheet: at half the height of the screen, pulled up to all of it; the list scrolls once it is up.
  Widget _photoSheet(Widget child) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    const km = [3, 5, 8, 2, 11, 6, 4, 9, 7, 12, 5, 10];
    const kinds = [
      'Flowers',
      'Water',
      'Night',
      'Peaks',
      'Flowers',
      'Night',
      'Flowers',
      'Water',
      'Night',
      'Peaks',
      'Water',
      'Peaks',
    ];
    final shown = [
      for (var i = 0; i < km.length; i++)
        if (km[i] >= _length.start &&
            km[i] <= _length.end &&
            (_kinds.isEmpty || _kinds.contains(kinds[i])))
          i,
    ];
    const walks = [
      'Meadow above the pass',
      'Cliffs at low tide',
      'Night on the ridge',
      'Larkspur and lupine',
      'The north face',
      'Stars over the tarn',
      'Wildflowers in July',
      'Basalt steps',
      'Moonrise',
      'Alpine fir',
      'Sea stacks',
      'Last light',
    ];
    return GlassSheet(
      open: _photos,
      onOpenChanged: (on) => setState(() => _photos = on),
      brightness: _brightness,
      heights: const [.5, 1],
      semanticLabel: 'Photographs',
      content: (context) => DefaultTextStyle.merge(
        style: TextStyle(color: ink, shadows: const []),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 26, 28, 4),
              child: Row(
                spacing: 14,
                children: [
                  const Expanded(
                    child: Text(
                      'Three walks, twelve photographs',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 21,
                      ),
                    ),
                  ),
                  GlassButton(
                    onPressed: () => setState(() => _photos = false),
                    brightness: _brightness,
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            // Which walks, by their length: the span's words show above while a knob is pulled.
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 26, 28, 8),
              child: Row(
                spacing: 14,
                children: [
                  Text(
                    'Length',
                    style: TextStyle(
                      fontSize: 15,
                      color: ink.withValues(alpha: _dark ? .76 : .65),
                    ),
                  ),
                  Expanded(
                    child: GlassRangeSlider(
                      values: _length,
                      min: 1,
                      max: 12,
                      step: 1,
                      minGap: 1,
                      brightness: _brightness,
                      startLabel: 'Shortest',
                      endLabel: 'Longest',
                      semanticFormatterCallback: (v) => '${v.round()} km',
                      spanLabel: (v) =>
                          '${v.start.round()} to ${v.end.round()} km',
                      onChanged: (v) => setState(
                        () => _length = RawRangeValues(
                          v.start.roundToDouble(),
                          v.end.roundToDouble(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Which kinds: none chosen shows them all.
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 4, 28, 12),
              child: GlassChips(
                children: [
                  for (final kind in const [
                    'Flowers',
                    'Water',
                    'Night',
                    'Peaks',
                  ])
                    GlassChip(
                      label: Text(kind),
                      selected: _kinds.contains(kind),
                      brightness: _brightness,
                      onSelected: (on) => setState(
                        () => on ? _kinds.add(kind) : _kinds.remove(kind),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: GlassListSection.marginOf(context)
                    .copyWith(bottom: 20),
                itemCount: shown.length,
                itemBuilder: (context, n) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    spacing: 14,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/${_Article.photos[shown[n] % 3]}.jpg',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              walks[shown[n]],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Walk ${shown[n] ~/ 4 + 1}, photograph ${shown[n] % 4 + 1}, ${km[shown[n]]} km',
                              style: TextStyle(
                                fontSize: 15,
                                color: ink.withValues(alpha: _dark ? .76 : .65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      child: child,
    );
  }

  void _toggle() => setState(() => _open = !_open);
  void _swap() => setState(
    () => _kind = _kind == GlassKind.regular
        ? GlassKind.clear
        : GlassKind.regular,
  );

  // The glass button says what it did, with Undo; the toast comes out of it.
  final _toasts = GlobalKey<GlassToasterState>();
  void _swapTold() {
    _swap();
    _toasts.currentState?.show(
      RawToast(
        id: 'kind',
        message: _clear ? 'Clear glass' : 'Regular glass',
        actionLabel: 'Undo',
        onAction: _swap,
      ),
      from: 'kind',
    );
  }

  void _flip() =>
      setState(() => _brightness = _dark ? Brightness.light : Brightness.dark);
}

/// One line of a menu.
/// The page under the glass: photos, text, flat colour and stripes.
class _Article extends StatelessWidget {
  const _Article({
    super.key,
    required this.night,
    required this.photosOnly,
    required this.dusk,
    required this.warm,
  });
  final double night, dusk;
  final bool warm;
  final bool photosOnly;

  static const photos = ['meadow', 'cliffs', 'night'];

  @override
  Widget build(BuildContext context) {
    final paper = Color.lerp(
      const Color(0xFFFFFFFF),
      const Color(0xFF121316),
      night,
    )!;
    // Under clear glass the photos are dimmed, so that light labels stay readable on bright sky.
    Widget photo(String name, double height) => TweenAnimationBuilder(
      tween: Tween(end: warm ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, warm, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            Color.from(
              alpha: 1 - (photosOnly ? .65 : 1) * (1 - .6 * dusk),
              red: .01,
              green: .02,
              blue: .06,
            ),
            Color.from(alpha: .2 * warm, red: 1, green: .55, blue: .15),
          ),
        ),
        child: child,
      ),
      child: Image.asset(
        'assets/$name.jpg',
        height: height,
        fit: BoxFit.cover,
        width: double.infinity,
        gaplessPlayback: true,
      ),
    );
    Widget words(String title, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Text(text, style: const TextStyle(fontSize: 17, height: 1.5)),
            ],
          ),
        ),
      ),
    );
    return ColoredBox(
      color: paper,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          photo('meadow', math.max(760, MediaQuery.heightOf(context))),
          if (!photosOnly) ...[
            words('Above the tree line', _text),
            const _Stripes(),
          ],
          photo('cliffs', 700),
          if (!photosOnly) ...[
            words('Where stars begin', _text),
            const _Swatches(),
          ],
          photo('night', 780),
          if (!photosOnly) ...[
            words('After closing time', _text),
            const SizedBox(height: 160),
          ],
        ],
      ),
    );
  }

  static const _text =
      'Light bends where the glass is thick and passes where it is flat. A page scrolls beneath, and every word has to stay '
      'readable above it. The rim catches the light, the middle scatters it, and the shadow tells you how high the sheet floats.\n\n'
      'We walked up in the morning while the slope was still in shade. By ten the far ridge had turned from blue to green, and the '
      'flowers along the path had opened. Nobody spoke much. The wind did most of the talking, and the stones did the rest.';
}

class _Stripes extends StatelessWidget {
  const _Stripes();
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 360,
    child: CustomPaint(painter: _StripePainter()),
  );
}

class _StripePainter extends CustomPainter {
  const _StripePainter();
  static const _inks = [
    Color(0xFFE4572E),
    Color(0xFFF3A712),
    Color(0xFF29335C),
    Color(0xFF669BBC),
    Color(0xFFF7F3E8),
  ];
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    var i = 0;
    for (var x = -size.height; x < size.width; x += 34) {
      final p = Path()
        ..addPolygon([
          Offset(x, size.height),
          Offset(x + 34, size.height),
          Offset(x + 34 + size.height, 0),
          Offset(x + size.height, 0),
        ], true);
      canvas.drawPath(p, Paint()..color = _inks[i++ % _inks.length]);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => false;
}

class _Swatches extends StatelessWidget {
  const _Swatches();
  static const _inks = [
    Color(0xFF000000),
    Color(0xFF7F7F7F),
    Color(0xFFFFFFFF),
    Color(0xFFFF3B30),
    Color(0xFF0A7AFF),
    Color(0xFF30C552),
  ];
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 420,
    child: Column(
      children: [
        for (var r = 0; r < 2; r++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < 3; c++)
                  Expanded(child: ColoredBox(color: _inks[r * 3 + c])),
              ],
            ),
          ),
      ],
    ),
  );
}

enum _Mark { drop, sun, moon, home, grid, person, plus, close, dots }

/// Plain line icons, drawn on a 24-point grid.
// A mark as large as its place, in the colour of the icons around it.
class _MenuIcon extends StatelessWidget {
  const _MenuIcon(this.mark);
  final _Mark mark;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: CustomPaint(
      painter: _MarkPainter(mark, IconTheme.of(context).color!),
    ),
  );
}

// A mark in the colour of the icons around it.
class _Icon extends StatelessWidget {
  const _Icon(this.mark);
  final _Mark mark;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 26,
    child: CustomPaint(
      painter: _MarkPainter(mark, IconTheme.of(context).color!),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.mark, this.color);
  final _Mark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.translate((size.width - 24) / 2, (size.height - 24) / 2);
    switch (mark) {
      case _Mark.drop:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.5)
            ..cubicTo(15.5, 8, 18, 11, 18, 14.3)
            ..arcToPoint(
              const Offset(6, 14.3),
              radius: const Radius.circular(6),
            )
            ..cubicTo(6, 11, 8.5, 8, 12, 3.5)
            ..close(),
          pen,
        );
      case _Mark.sun:
        canvas.drawCircle(const Offset(12, 12), 4, pen);
        for (var i = 0; i < 8; i++) {
          final v = Offset.fromDirection(i * math.pi / 4);
          canvas.drawLine(
            const Offset(12, 12) + v * 7,
            const Offset(12, 12) + v * 9,
            pen,
          );
        }
      case _Mark.moon:
        canvas.drawPath(
          Path()
            ..moveTo(19.5, 14.2)
            ..arcToPoint(
              const Offset(9.8, 4.5),
              radius: const Radius.circular(8),
            )
            ..arcToPoint(
              const Offset(19.5, 14.2),
              radius: const Radius.circular(8),
              largeArc: true,
              clockwise: false,
            )
            ..close(),
          pen,
        );
      case _Mark.home:
        canvas.drawPath(
          Path()
            ..moveTo(4, 11)
            ..lineTo(12, 4.2)
            ..lineTo(20, 11)
            ..moveTo(6, 9.6)
            ..lineTo(6, 19.5)
            ..lineTo(18, 19.5)
            ..lineTo(18, 9.6),
          pen,
        );
      case _Mark.grid:
        for (final o in const [
          Offset(4.5, 4.5),
          Offset(13.5, 4.5),
          Offset(4.5, 13.5),
          Offset(13.5, 13.5),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              o & const Size(6, 6),
              const Radius.circular(1.6),
            ),
            pen,
          );
        }
      case _Mark.dots:
        for (final x in const [5.5, 12.0, 18.5]) {
          canvas.drawCircle(Offset(x, 12), 1.9, Paint()..color = color);
        }
      case _Mark.plus:
        canvas.drawPath(
          Path()
            ..moveTo(12, 5)
            ..lineTo(12, 19)
            ..moveTo(5, 12)
            ..lineTo(19, 12),
          pen,
        );
      case _Mark.close:
        canvas.drawPath(
          Path()
            ..moveTo(7, 7)
            ..lineTo(17, 17)
            ..moveTo(17, 7)
            ..lineTo(7, 17),
          pen,
        );
      case _Mark.person:
        canvas.drawCircle(const Offset(12, 8.2), 3.7, pen);
        canvas.drawPath(
          Path()
            ..moveTo(4.8, 19.8)
            ..cubicTo(5.6, 15.4, 8.6, 14.2, 12, 14.2)
            ..cubicTo(15.4, 14.2, 18.4, 15.4, 19.2, 19.8),
          pen,
        );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.color != color;
}

// Glass to drag about the page.
class _Drag extends StatefulWidget {
  const _Drag({required this.onMove, required this.child});

  final ValueChanged<Offset> onMove;
  final Widget child;

  @override
  State<_Drag> createState() => _DragState();
}

class _DragState extends State<_Drag> {
  bool _held = false;

  void _hold(bool held) => setState(() => _held = held);

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: _held ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => _hold(true),
      onPanUpdate: (move) => widget.onMove(move.delta),
      onPanEnd: (_) => _hold(false),
      onPanCancel: () => _hold(false),
      child: widget.child,
    ),
  );
}

class _Fade extends Curve {
  const _Fade();

  @override
  double transformInternal(double t) => math.pow(t, 1.62).toDouble();
}
