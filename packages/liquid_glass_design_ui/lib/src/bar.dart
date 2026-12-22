import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart' show markLargeTitle;
import 'built_in_words.dart';
import 'glass.dart';
import 'hover.dart';
import 'laws.dart';
import 'margin.dart';
import 'menu.dart' show GlassMenu;
import 'menu_item.dart';
import 'motion.dart';
import 'programs.dart';
import 'ring.dart';
import 'run.dart';
import 'scroll_edge.dart';
import 'tones.dart';
import 'unfold.dart' show GlassUnfold, PressSource;

// Every number here is measured on Apple's own bars, iOS 27.2.

/// Where a bar lies. Its glass and its buttons are as large as Apple's are there.
enum GlassBarPlace {
  // Measured on Apple's.
  /// Along the top: buttons 44 points high (circles 44, buttons inside 36, 4 from the edge, 16 apart).
  top(height: 44, edge: 4, least: 36, apart: 16, words: 12.5, beside: 8),

  // Measured on Apple's.
  /// Along the bottom: buttons 48 points high (circles 48, buttons inside 38, 5 from the edge, 14 apart).
  bottom(height: 48, edge: 5, least: 38, apart: 14, words: 11.5, beside: 9);

  const GlassBarPlace({
    required this.height,
    required this.edge,
    required this.least,
    required this.apart,
    required this.words,
    required this.beside,
  });

  /// How high its glass is.
  final double height;

  /// How far a button lies inside the glass.
  @internal
  final double edge;

  /// How wide and high a button is at least.
  @internal
  final double least;

  /// How far apart two buttons on one glass are.
  @internal
  final double apart;

  /// The room on each side of words on a button.
  @internal
  final double words;

  // Measured on Apple's.
  /// The room on each side of an icon of 24 points. Apple's buttons are as wide as their symbol and about 10 points (top) or 11 (bottom) on
  /// each side of its ink (share 39 and 41, star 42.33, folder 46, book 45.67); an icon's ink is mostly 20 of its 24 points.
  @internal
  final double beside;
}

// Measured on Apple's.
/// How far apart two pieces of glass of one bar are (12 on both bars).
const double _between = 12;

// Measured on Apple's.
/// Words on bars grow with the text of the device, but no further than this: at accessibility2, Apple's titles and buttons are 21 points where
/// they are 17 at the usual size (1.23 and 1.23).
const double _mostText = 21 / 17;

/// One button of a bar: an icon, or words.
@immutable
class GlassBarItem {
  /// A button with [icon] or [label] on it, or both. Say what an icon does with [semanticLabel].
  const GlassBarItem({
    this.icon,
    this.label,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : menu = null,
       _ownLabel = null,
       assert(
         icon != null || label != null,
         'A button shows an icon or words.',
       );

  /// The button that goes back: a chevron pointing to the start of the line.
  const GlassBarItem.back({
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : icon = const _Chevron(),
       label = null,
       menu = null,
       _ownLabel = _back;

  /// The button that shows a hidden sidebar: a window with a narrow pane at its start.
  const GlassBarItem.sidebar({
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : icon = const SidebarGlyph(),
       label = null,
       menu = null,
       _ownLabel = _showSidebar;

  /// A button that opens a menu of [menu] out of its group's glass, as More does where a bar's buttons have gone into it: the whole group
  /// grows into the menu and goes back into it, as on iPadOS. A [GlassButtonGroup] holds one at most, and takes no tint with it.
  const GlassBarItem.menu({
    required Widget this.icon,
    required String this.semanticLabel,
    required List<GlassMenuItem> this.menu,
    this.focusNode,
    this.autofocus = false,
  }) : label = null,
       onPressed = null,
       _ownLabel = null;

  /// Its icon. It is 24 points large at the usual size of text, and in the colour of the words.
  final Widget? icon;

  /// Its words, mostly a [Text].
  final Widget? label;

  /// What a tap, Enter or Space does. It is faint and doesn't answer when null, unless it opens a [menu].
  final VoidCallback? onPressed;

  /// The rows of the menu it opens; null for a button that acts on its own.
  final List<GlassMenuItem>? menu;

  /// What a screen reader calls it; when null its words, or Back and Show Sidebar in the app's language.
  final String? semanticLabel;

  // What Back and Show Sidebar are called without a [semanticLabel].
  final String Function(BuildContext context)? _ownLabel;

  static String _back(BuildContext context) =>
      RawWidgetsLocalizations.of(context).backButtonTooltip;
  static String _showSidebar(BuildContext context) =>
      BuiltInWords.of(context).showSidebar;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;
}

// The place of the bar around a group, when it is in one.
class _Place extends InheritedWidget {
  const _Place({required this.place, required super.child});

  final GlassBarPlace place;

  static GlassBarPlace? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Place>()?.place;

  @override
  bool updateShouldNotify(_Place old) => old.place != place;
}

/// Whether [context] lies in a bar's row of buttons ([GlassNavigationBar], [GlassToolbar]): what is there keeps the bar's size. Not exported.
bool inGlassBar(BuildContext context) => _Place.of(context) != null;

/// [child] with its words and symbols no larger than a bar's grow. Not exported.
Widget glassBarText(BuildContext context, Widget child) =>
    _capped(context, child);

// Words on bars, no larger than Apple lets them grow.
Widget _capped(BuildContext context, Widget child) {
  final scaler = MediaQuery.textScalerOf(context);
  if (scaler.scale(17) <= 17 * _mostText) return child;
  final capped = scaler.clamp(maxScaleFactor: _mostText);
  return _Capped(
    outer: scaler,
    capped: capped,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: capped),
      child: child,
    ),
  );
}

// Where a bar caps its words: the size of text outside it, and the cap.
class _Capped extends InheritedWidget {
  const _Capped({
    required this.outer,
    required this.capped,
    required super.child,
  });

  final TextScaler outer, capped;

  @override
  bool updateShouldNotify(_Capped old) =>
      old.outer != outer || old.capped != capped;
}

/// The size of text at [context] without a bar's cap: what opens from a bar's button, as a menu does, takes the app's size of text. A size
/// that something else sets inside the bar stays. Not exported.
TextScaler glassScreenText(BuildContext context) {
  final cap = context.getInheritedWidgetOfExactType<_Capped>(),
      now = MediaQuery.textScalerOf(context);
  return cap != null && identical(now, cap.capped) ? cap.outer : now;
}

/// Buttons that share one capsule of glass, as the buttons of a bar do: the glass swells and stretches under a finger as one, and the words
/// or icon of the button that is held all but fade until it is let go.
///
/// A lone button is a group of one, a circle where it has an icon. With a [tint] the glass is dyed, for the one thing that matters most on the
/// screen (Done), and what is on it is white.
///
/// In a [GlassNavigationBar] or [GlassToolbar] it takes the size of that bar; elsewhere the size of [place]. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassButtonGroup(
///   items: [
///     GlassBarItem(icon: const Icon(Symbols.ios_share), semanticLabel: 'Share', onPressed: share),
///     GlassBarItem(icon: const Icon(Symbols.more_horiz), semanticLabel: 'More', onPressed: more),
///   ],
/// )
/// ```
class GlassButtonGroup extends StatefulWidget {
  /// Creates a group of [items].
  const GlassButtonGroup({
    super.key,
    required this.items,
    this.place,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
  });

  /// Its buttons, in reading order.
  final List<GlassBarItem> items;

  /// How large it is; the bar's around it, or [GlassBarPlace.top], when null.
  final GlassBarPlace? place;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye the glass in. The words on it are white, or black on a light colour; on one that lets light through, whichever of the
  /// two reads better.
  ///
  /// Off, the page's accent keeps a plain grey, and any other tint a grey as dark as itself, as a [GlassButton]'s does.
  final Color? tint;

  @override
  State<GlassButtonGroup> createState() => _GlassButtonGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(EnumProperty('place', place, defaultValue: null))
      ..add(EnumProperty('kind', kind))
      ..add(ColorProperty('tint', tint, defaultValue: null));
  }
}

class _GlassButtonGroupState extends State<GlassButtonGroup> {
  // Off, a dye keeps a little grey, as on GlassButton (a private copy of its rule, button.dart).
  static double _darker(Color tint) =>
      .53 *
      math.max(
        153 - 255 * (.2126 * tint.r + .7152 * tint.g + .0722 * tint.b),
        0,
      );

  static Color _faded(Color tint, {required bool dark, double darker = 0}) {
    final v = dark
        ? .2126 * tint.r + .7152 * tint.g + .0722 * tint.b
        : math.max(.5 - darker / 91, 0.0);
    final strength = dark || darker <= 45.5
        ? (dark ? .34 : .3)
        : math.min(.3 + (darker - 45.5) / 232, 1.0);
    return Color.from(alpha: strength * tint.a, red: v, green: v, blue: v);
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place ?? _Place.of(context) ?? GlassBarPlace.top,
        items = widget.items,
        tint = widget.tint;
    assert(items.isNotEmpty, 'A group has at least one button.');
    final menus = [for (final item in items) ?item.menu];
    assert(menus.length <= 1, 'A group opens one menu at most.');
    assert(menus.isEmpty || tint == null, 'A group with a menu takes no tint.');
    final on = items.any(
      (item) => item.onPressed != null || (item.menu?.isNotEmpty ?? false),
    );
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    final accent = GlassScope.accentOf(context);
    final darker = tint == null || on || dark || tint == accent
        ? 0.0
        : _darker(tint);
    // Clear glass is dark for everyone who asks for less transparency or more contrast, and what is on it white.
    final shade =
        widget.kind == GlassKind.clear &&
        (GlassScope.reduceTransparencyOf(context) ||
            GlassScope.highContrastOf(context));
    final round = items.length == 1 && items.single.label == null;
    final shape = const GlassShape.capsule();
    final row = TonesChange(
      // On a dye the words are white; off, the dye is all but gone and they are as on any glass (137 on 215, 111 on 60). A light
      // dye takes dark words (a check of 27 on 89, 183, 255).
      brightness: tint != null && on
          ? wordsOn(tint, dark || shade ? Brightness.dark : Brightness.light)
          : (shade ? Brightness.dark : widget.brightness),
      builder: (context, night, strong) => SizedBox(
        height: place.height,
        width: round ? place.height : null,
        child: Padding(
          padding: EdgeInsets.all(place.edge),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) SizedBox(width: place.apart),
                _Button(
                  item: item,
                  place: place,
                  round: round,
                  night: night,
                  strong: strong,
                  dyed: tint != null,
                  first: i == 0,
                  last: i == items.length - 1,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    // With a menu the glass is the menu's: the button asks it to open, and the whole group grows into the menu and goes back into it.
    if (menus.isNotEmpty) {
      final opener = items.firstWhere((item) => item.menu != null);
      return _capped(
        context,
        GlassMenu(
          items: menus.single,
          kind: widget.kind,
          brightness: widget.brightness,
          semanticLabel: opener.semanticLabel,
          button: false,
          child: row,
        ),
      );
    }
    return _capped(
      context,
      Glass(
        kind: widget.kind,
        shape: shape,
        brightness: widget.brightness,
        tint: tint == null || on
            ? tint
            : _faded(tint, dark: dark, darker: darker),
        touch: on ? const GlassTouch() : null,
        child: row,
      ),
    );
  }
}

// One button on a group's glass.
class _Button extends StatefulWidget {
  const _Button({
    required this.item,
    required this.place,
    required this.round,
    required this.night,
    required this.strong,
    required this.dyed,
    required this.first,
    required this.last,
  });

  final GlassBarItem item;
  final GlassBarPlace place;
  // A lone icon: a circle as high as the bar, whatever the icon's width.
  final bool round;
  final double night, strong;
  final bool dyed, first, last;

  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> with SingleTickerProviderStateMixin {
  // How much of what is on it shows: held, it all but fades at once (to .10 to .14 within the first frame); let go, it comes back on a spring
  // of .5 s without a swing (fit over 27 frames of two presses, rms .024 of the way).
  static const held = .12;
  static final _back = spring(500, 0);

  late final _shown = AnimationController.unbounded(vsync: this, value: 1);
  Set<WidgetState> _states = const {};
  final _press = PressSource();

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  void _changed(Set<WidgetState> states) {
    final was = _states;
    if (setEquals(states, was)) return;
    final down = states.contains(WidgetState.pressed);
    if (down != was.contains(WidgetState.pressed) && !widget.dyed) {
      if (down || Moves.of(context) == Moves.none) {
        _shown.value = down ? held : 1;
      } else {
        _shown.animateWith(
          SpringSimulation(
            _back,
            _shown.value,
            1,
            _shown.velocity,
            tolerance: const Tolerance(distance: 1e-3, velocity: 1e-2),
          ),
        );
      }
    }
    setState(() => _states = {...states});
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item, place = widget.place, menu = item.menu;
    // A menu's button asks its group's glass to open it, on its first row when the keyboard pressed it.
    final act =
        item.onPressed ??
        (menu == null || menu.isEmpty
            ? null
            : () => GlassUnfold.ask(context, keys: _press.keys));
    final off = act == null;
    final night = widget.night, contrast = widget.strong;
    // Off, it lies 81 levels under light glass and 52 over dark glass (.32 and .23 of the ink).
    final faint = (.32 + (.23 - .32) * night) + .12 * contrast;
    final ink = Color.lerp(
      const Color(0xFF000000),
      const Color(0xFFFFFFFF),
      night,
    )!.withValues(alpha: off ? faint : 1);
    final label = item.label,
        icon = item.icon,
        hovered = hoverShown(context, _states);
    Widget face = DefaultTextStyle.merge(
      // Medium, as Apple's (stems of 5 to 6 pixels at 3x, where its semibold title has 6 to 7).
      style: TextStyle(
        fontSize: 17,
        fontWeight: widget.dyed ? FontWeight.w600 : FontWeight.w500,
        height: 1.2,
        color: ink,
        decoration: TextDecoration.none,
      ),
      maxLines: 1,
      child: IconTheme.merge(
        data: IconThemeData(size: 24, color: ink, applyTextScaling: true),
        child: label == null
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.round ? 0 : place.beside,
                ),
                child: Center(widthFactor: 1, child: icon),
              )
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: place.words),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    ?icon,
                    Flexible(child: label),
                  ],
                ),
              ),
      ),
    );
    face = FadeTransition(opacity: _shown, child: face);
    final room = BoxConstraints(
      minWidth: place.least,
      minHeight: place.least,
      maxHeight: place.least,
    );
    // The ring follows the button's own share of the glass: the whole capsule for a lone button.
    final edge = place.edge, lone = widget.first && widget.last;
    // Under a pointer, on a desktop: a lone button darkens all over in the light and lightens in the dark, and in a group a capsule lies on the
    // button's own place (255 to 243.5, 69 to 78; 30 by 28 in a bar of 36, as ours of 40 by 36 in one of 44): a 4.6 % black, a 4.8 % white, at
    // once. On an iPad, as on an iPhone, nothing marks it before a press.
    final grow = lone ? EdgeInsets.all(edge) : EdgeInsets.zero;
    return _press.wrap(
      RawButton(
        onPressed: act,
        focusNode: item.focusNode,
        autofocus: item.autofocus,
        semanticLabel: item.semanticLabel ?? item._ownLabel?.call(context),
        onStatesChanged: _changed,
        builder: (context, states, _) => CustomPaint(
          foregroundPainter: states.contains(WidgetState.focused)
              ? _CellRing(GlassScope.accentOf(context), edge)
              : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: _Cell(grow),
              color: pointed(night, hovered && !off ? 1 : 0),
            ),
            child: ConstrainedBox(constraints: room, child: face),
          ),
        ),
      ),
    );
  }
}

// A capsule on a button's own place, grown by [grow]: by the glass's edge, it is the button's share of its group's glass.
class _Cell extends ShapeBorder {
  const _Cell(this.grow);

  final EdgeInsets grow;

  static Path of(Rect place, EdgeInsets grow) {
    final cell = grow.inflateRect(place);
    return Path()..addRRect(
      RRect.fromRectAndRadius(cell, Radius.circular(cell.shortestSide / 2)),
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      of(rect, grow);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      of(rect, grow);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => _Cell(grow * t);

  @override
  bool operator ==(Object other) => other is _Cell && other.grow == grow;

  @override
  int get hashCode => grow.hashCode;
}

// The keyboard's ring round a button's share of its group: its own place, grown to the glass's edge.
class _CellRing extends CustomPainter {
  const _CellRing(this.accent, this.edge);

  final Color accent;
  final double edge;

  @override
  void paint(Canvas canvas, Size size) {
    RingPainter.draw(
      canvas,
      _Cell.of(Offset.zero & size, EdgeInsets.all(edge)),
      accent,
    );
  }

  @override
  bool shouldRepaint(_CellRing old) => old.accent != accent || old.edge != edge;
}

// Apple's back chevron: 11 by 19 points of ink in a 44 point circle. It points to the start of the line.
/// Tells a [GlassNavigationBar] inside a [GlassSplitView] how to show the split view's hidden sidebar (null while it shows), and in a narrow
/// split view's stack how to go back to the column before.
class SplitBarScope extends InheritedWidget {
  /// Hands [show] and [back] to the bars in [child].
  const SplitBarScope({
    super.key,
    required this.show,
    this.showLabel,
    this.back,
    this.backLabel,
    this.desktopRows,
    required super.child,
  }) : beyond = 0;

  /// Lets the bars in [child] go on [beyond] past the page's end, over a column there such as an inspector.
  const SplitBarScope.over(this.beyond, {super.key, required super.child})
    : show = null,
      showLabel = null,
      back = null,
      backLabel = null,
      desktopRows = null;

  /// Shows the sidebar again; null where it is there.
  final VoidCallback? show;

  /// What a screen reader says for the button that calls [show]; the app's language's when null.
  final String? showLabel;

  /// Goes back to the column before, where a narrow split view stacks its columns; null elsewhere.
  final VoidCallback? back;

  /// What a screen reader says for the button that calls [back]; the app's language's when null.
  final String? backLabel;

  /// Around a list's column, whether its rows stand as a Mac's do, as its split view has them; null elsewhere.
  final bool? desktopRows;

  /// How far a bar goes on past the end of the page's padding.
  final double beyond;

  /// The [show] of the nearest split view around [context].
  static VoidCallback? showOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.show;

  /// The [showLabel] of the nearest scope around [context].
  static String? showLabelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.showLabel;

  /// The [back] of the nearest split view around [context].
  static VoidCallback? backOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.back;

  /// The [backLabel] of the nearest scope around [context].
  static String? backLabelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.backLabel;

  /// The [beyond] of the nearest scope around [context]; 0 where there is none.
  static double beyondOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.beyond ?? 0;

  /// The [desktopRows] of the nearest scope around [context].
  static bool? desktopRowsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.desktopRows;

  @override
  bool updateShouldNotify(SplitBarScope old) =>
      old.show != show ||
      old.showLabel != showLabel ||
      old.back != back ||
      old.backLabel != backLabel ||
      old.desktopRows != desktopRows ||
      old.beyond != beyond;
}

/// How the rows of a list in a column of its own stand on the page: the chosen one's fill [inset] from the column's sides with corners of
/// [round], the words [words] into it.
class ColumnRows {
  const ColumnRows._({
    required this.inset,
    required this.words,
    required this.round,
  });

  /// As in the middle column of an iPad's split view.
  static const pad = ColumnRows._(inset: 16, words: 8, round: 26);

  /// As the rows of a Mac's sidebar.
  static const desktop = ColumnRows._(inset: 10, words: 12, round: 8.5);

  /// Those of the list's column around [context]; outside a split view, as the app presents itself.
  static ColumnRows of(BuildContext context) =>
      SplitBarScope.desktopRowsOf(context) ?? presentsAsDesktop(context)
      ? desktop
      : pad;

  /// The room beside a row's fill, that before its words, and its corners' radius.
  final double inset, words, round;

  /// Where the words start, from the column's side.
  double get start => inset + words;
}

/// Where a [GlassSplitView]'s sidebar of tabs that comes over the page grows from, and goes back to: the glass of its [GlassTabBar.strip],
/// which says where it lies and lies hidden while the sidebar is out.
class StripSource extends ChangeNotifier {
  /// Where the strip's glass lay on the screen when it was painted last; null until then.
  Rect? rect;

  /// The strip's Show Sidebar, where the keyboard goes back to with the sidebar; null without one.
  FocusNode? button;

  /// Whether the sidebar is out, the strip hidden under it.
  bool get hidden => _hidden;
  bool _hidden = false;
  set hidden(bool value) {
    if (value == _hidden) return;
    _hidden = value;
    notifyListeners();
  }

  /// The source of the nearest split view around [context].
  static StripSource? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StripScope>()?.source;
}

/// Hands a split view's [StripSource] to the strip in [child].
class StripScope extends InheritedWidget {
  /// Hands [source] to the strip in [child].
  const StripScope({super.key, required this.source, required super.child});

  /// Where the strip says it lies.
  final StripSource source;

  @override
  bool updateShouldNotify(StripScope old) => old.source != source;
}

/// A strip's glass: it tells the split view's [StripSource] where it lies and hides while the sidebar is out.
class StripMark extends StatelessWidget {
  /// Marks [child] as the strip's glass.
  const StripMark({super.key, required this.child});

  /// The strip's glass.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final source = StripSource.of(context);
    if (source == null) return child;
    return _Spot(
      source: source,
      child: ListenableBuilder(
        listenable: source,
        builder: (context, child) => IgnorePointer(
          ignoring: source.hidden,
          child: Opacity(opacity: source.hidden ? 0 : 1, child: child),
        ),
        child: child,
      ),
    );
  }
}

class _Spot extends SingleChildRenderObjectWidget {
  const _Spot({required this.source, super.child});

  final StripSource source;

  @override
  _RenderSpot createRenderObject(BuildContext context) => _RenderSpot(source);

  @override
  void updateRenderObject(BuildContext context, _RenderSpot renderObject) =>
      renderObject.source = source;
}

// Says where it lies each time it is painted, hidden or not.
class _RenderSpot extends RenderProxyBox {
  _RenderSpot(this.source);

  StripSource source;

  @override
  void paint(PaintingContext context, Offset offset) {
    source.rect = localToGlobal(Offset.zero) & size;
    super.paint(context, offset);
  }
}

// Paints its child in the overlay, above what lies over the page (an inspector's glass), where its own place is; that place takes the
// child's size once the child has been laid out.
class _Lift extends StatefulWidget {
  const _Lift({required this.child});

  final Widget child;

  @override
  State<_Lift> createState() => _LiftState();
}

class _LiftState extends State<_Lift> {
  final _link = LayerLink();
  final _shown = OverlayPortalController();
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _shown.show();
  }

  // The child lies on its place's top left corner, which does not hang on the place's size (a follower anchored to the place's end would
  // keep the size it had when it was last painted). Until its place has its size it is not shown.
  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _shown,
    overlayChildBuilder: (context) => Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        child: Visibility.maintain(
          visible: _size != Size.zero,
          child: _Measured(
            onSize: (size) =>
                mounted && size != _size ? setState(() => _size = size) : null,
            child: widget.child,
          ),
        ),
      ),
    ),
    child: CompositedTransformTarget(
      link: _link,
      child: SizedBox.fromSize(size: _size),
    ),
  );
}

class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onSize, super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) =>
      renderObject.onSize = onSize;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onSize);

  ValueChanged<Size> onSize;
  Size? _told;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _told) return;
    _told = size;
    final now = size;
    SchedulerBinding.instance.addPostFrameCallback((_) => onSize(now));
  }
}

/// The sidebar's symbol, drawn in the icon's colour: a window with a narrow pane at its start, the pane's three lines of words in it.
class SidebarGlyph extends StatelessWidget {
  /// Creates it.
  const SidebarGlyph({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        scale = theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size) / size
            : 1.0;
    return CustomPaint(
      size: Size.square(size * scale),
      painter: _SidebarPainter(
        theme.color ?? const Color(0xFF000000),
        Directionality.of(context) == TextDirection.rtl,
        scale,
      ),
    );
  }
}

class _SidebarPainter extends CustomPainter {
  const _SidebarPainter(this.color, this.rtl, this.scale);

  final Color color;
  final bool rtl;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final c = size.center(Offset.zero),
        w = 11.5 * scale,
        h = 9 * scale,
        line = 1.8 * scale;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 2 * w, height: 2 * h),
        Radius.circular(3.6 * scale),
      ),
      stroke,
    );
    final pane = c.dx - w + 7.6 * scale;
    canvas.drawLine(Offset(pane, c.dy - h), Offset(pane, c.dy + h), stroke);
    for (var i = 0; i < 3; i++) {
      final y = c.dy - h + (3.4 + 2.6 * i) * scale;
      canvas.drawLine(
        Offset(c.dx - w + 2.8 * scale, y),
        Offset(pane - 2.4 * scale, y),
        stroke..strokeWidth = line * .8,
      );
    }
  }

  @override
  bool shouldRepaint(_SidebarPainter old) =>
      old.color != color || old.rtl != rtl || old.scale != scale;
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        scale = theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size) / size
            : 1.0;
    return CustomPaint(
      size: Size.square(size * scale),
      painter: _ChevronPainter(
        theme.color ?? const Color(0xFF000000),
        Directionality.of(context) == TextDirection.rtl,
        scale,
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color, this.rtl, this.scale);

  final Color color;
  final bool rtl;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        w = 4.4 * scale,
        h = 8.3 * scale,
        s = rtl ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + s * w, c.dy - h)
        ..lineTo(c.dx - s * w, c.dy)
        ..lineTo(c.dx + s * w, c.dy + h),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color || old.rtl != rtl || old.scale != scale;
}

/// The bar at the top of a screen: a title in the middle, and buttons of glass at its start and end. The bar itself has no glass; what
/// scrolls under it shows between the buttons, as on iOS.
///
/// It lies under the top of the safe area and 20 points from the sides. With [large], the title stands large under the buttons, at the
/// start, and the bar is higher. Given the [controller] of what scrolls under it, the large title goes up with the page, and once it has
/// gone under the buttons the small title comes in its place, in the middle; it goes the other way back.
///
/// [leading] and [trailing] are mostly [GlassButtonGroup]s, 12 points apart; buttons in one group share their glass. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassNavigationBar(
///   title: const Text('Coast'),
///   leading: [GlassButtonGroup(items: [GlassBarItem.back(onPressed: () => Navigator.pop(context))])],
///   trailing: [GlassButtonGroup(items: [share, more])],
/// )
/// ```
class GlassNavigationBar extends StatefulWidget {
  /// Creates a navigation bar.
  const GlassNavigationBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading = const [],
    this.trailing = const [],
    this.large = false,
    this.smallTitle = true,
    this.controller,
    this.scrollEdge = true,
    this.scrollEdgeColor,
    this.brightness,
  });

  /// The title, mostly a [Text]: 17 points semibold, or 15 over a [subtitle]; 34 points bold when [large].
  final Widget? title;

  /// Words under the small title, 12 points in a soft grey.
  final Widget? subtitle;

  /// What lies at the start: groups of buttons.
  final List<Widget> leading;

  /// What lies at the end: groups of buttons.
  final List<Widget> trailing;

  /// Whether the title stands large under the buttons.
  final bool large;

  /// Whether the small title shows in the middle of the bar; with [large], once the large one has gone under the buttons. Off where
  /// something else holds the middle, as an iPad's tabs along the top do: a page with a [large] title then goes under them with no title
  /// there, and one without has its title on a line of its own under the buttons, in the middle, the bar [lineHeight] higher.
  final bool smallTitle;

  /// What scrolls under the bar, for a [large] title to go up with it, and for the soft edge to come once something is under the bar.
  final ScrollController? controller;

  /// Whether what scrolls under the bar is blurred and veiled, so that the bar stands clear of it, as on iOS. Without a [controller] the
  /// edge is always there; over a page that doesn't scroll, turn it off.
  final bool scrollEdge;

  /// The colour what scrolls under the bar fades to. White on a light page and near black on a dark one when null, as iOS's is over a
  /// grouped list's grey too; give a page's own colour only where the page is painted in it.
  final Color? scrollEdgeColor;

  /// Light or dark words; the platform's when null.
  final Brightness? brightness;

  // Measured on Apple's.
  /// How much higher the bar is with a large title on a phone, 10 points less on an iPad (168 against 116 under the safe area of 62; the title's words 13.67 under
  /// the buttons' row and 40.67 high).
  static const largeHeight = 62.0;

  // Measured on Apple's.
  /// How much higher the bar is where its title has a line of its own under the buttons (the title's words 21.5 under the buttons and 21
  /// high, in the middle of the window).
  static const lineHeight = 44.0;

  // Measured on an iPhone on its side (iOS 27.2): with no status bar and nothing above it, iOS still keeps the bar's 44-point buttons
  // 24 points from the top (their circle 24 to 68); upright, they start right under the status bar.
  /// How far below the top of a phone's window the buttons start where the window has nothing above it, as a browser's has not.
  static const bareTop = 24.0;

  /// Where the bar's buttons start: under the safe area's top, or [bareTop] down on a phone whose window has none. A page that lays out
  /// room for the bar takes its top from here.
  static double topOf(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return top > 0 || MediaQuery.sizeOf(context).shortestSide >= 600
        ? top
        : bareTop;
  }

  @override
  State<GlassNavigationBar> createState() => _GlassNavigationBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(IntProperty('leading', leading.length))
      ..add(IntProperty('trailing', trailing.length));
  }
}

class _GlassNavigationBarState extends State<GlassNavigationBar>
    with SingleTickerProviderStateMixin {
  // The soft grey of a subtitle (138, 138, 142 on white, 141 on black; 99, 99, 105 and 164, 164, 171).
  static const _soft = Tones(
    Color(0x993C3C43),
    Color(0x99EBEBF5),
    Color(0xCC3C3C43),
    Color(0xB3EBEBF5),
  );
  static const _ink = Tones(
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  );

  // How far the small title has come in place of the large one. It comes in .33 s once the large title has gone under the buttons, and goes
  // back as quickly (from 10 to 98 % of its ink in .33 s, the page at 65 points; gone in .15 to .4 s).
  late final _small = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 330),
    value: widget.large ? 0 : 1,
  );

  // A column of an iPad's split view is 340 points wide; the least window, 375.
  static const _narrow = 420.0;

  // On an iPad the large title stands 10 points higher, and the bar is 10 points less high under it (the title's words 76 to 100.5 down, the
  // list's rows from 116).
  bool _pad = false;
  double get _largeHigh => _pad
      ? GlassNavigationBar.largeHeight - 10
      : GlassNavigationBar.largeHeight;
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_scrolled);
    _mark(widget, true);
    _scrolled();
  }

  // A large title rides on what scrolls under it, which gives more past its edge (GlassBouncingScrollPhysics).
  static void _mark(GlassNavigationBar bar, bool on) {
    final controller = bar.controller;
    if (bar.large && controller != null) markLargeTitle(controller, on);
  }

  @override
  void didUpdateWidget(GlassNavigationBar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_scrolled);
      widget.controller?.addListener(_scrolled);
    }
    if (old.controller != widget.controller || old.large != widget.large) {
      _mark(old, false);
      _mark(widget, true);
    }
    _scrolled();
  }

  @override
  void dispose() {
    _mark(widget, false);
    widget.controller?.removeListener(_scrolled);
    _small.dispose();
    super.dispose();
  }

  void _scrolled() {
    final controller = widget.controller;
    final offset =
        controller != null &&
            controller.hasClients &&
            controller.positions.length == 1
        ? controller.offset
        : 0.0;
    final small = !widget.large || offset >= _largeHigh;
    if (offset != _offset && mounted) setState(() => _offset = offset);
    if (small ==
        (_small.status == AnimationStatus.forward ||
            _small.status == AnimationStatus.completed)) {
      return;
    }
    if (!mounted || Moves.of(context) == Moves.none) {
      _small.value = small ? 1 : 0;
    } else {
      small ? _small.forward() : _small.reverse();
    }
  }

  static Widget _row(List<Widget> children) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: _between,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    final bar = widget,
        title = bar.title,
        subtitle = bar.subtitle,
        beyond = SplitBarScope.beyondOf(context);
    var safe = MediaQuery.paddingOf(context)
        .copyWith(top: GlassNavigationBar.topOf(context));
    if (beyond > 0) {
      safe = Directionality.of(context) == TextDirection.rtl
          ? safe.copyWith(left: math.max(safe.left - beyond, 0))
          : safe.copyWith(right: math.max(safe.right - beyond, 0));
    }
    // On an iPad the bar is 64 high, its buttons 10 from the top and from the sides, its title in the middle (circles 9.5 to 54.5 and 9.5
    // in, the title's ink 26 to 38). Under a status bar it starts 10 points higher, its buttons at the safe area's top, and all under it
    // with them (circles 31.5 to 76 under a safe area of 32). On a phone they and the large title keep the phone's side margin.
    final pad = MediaQuery.sizeOf(context).shortestSide >= 600,
        high = pad ? 64.0 : GlassBarPlace.top.height,
        side = pad ? 10.0 : sideMargin(context);
    if (pad) safe = safe.copyWith(top: math.max(safe.top - 10, 0));
    _pad = pad;
    // Over a column at the page's end the titles keep off it: the room the column takes at the end of the row of buttons.
    final keep = beyond > 0
        ? math.max(
            beyond -
                side -
                (Directionality.of(context) == TextDirection.rtl
                    ? safe.left
                    : safe.right),
            0.0,
          )
        : 0.0;
    // In a split view whose sidebar is hidden, the bar of the page starts with the button that shows it again; in a narrow one's stack the
    // bar of a column over another starts with Back.
    final show = SplitBarScope.showOf(context),
        back = SplitBarScope.backOf(context);
    // Over a list whose rows stand as a Mac's, the title starts where their words do.
    final over = back == null && (SplitBarScope.desktopRowsOf(context) ?? false)
        ? ColumnRows.desktop.start - side
        : null;
    final leading = [
      if (back != null)
        GlassButtonGroup(
          items: [
            GlassBarItem.back(
              onPressed: back,
              semanticLabel: SplitBarScope.backLabelOf(context),
            ),
          ],
        ),
      if (show != null)
        GlassButtonGroup(
          items: [
            GlassBarItem.sidebar(
              onPressed: show,
              semanticLabel: SplitBarScope.showLabelOf(context),
            ),
          ],
        ),
      ...bar.leading,
    ];
    return _Place(
      place: GlassBarPlace.top,
      child: _capped(
        context,
        TonesChange(
          brightness: bar.brightness,
          builder: (context, dark, strong) {
            final ink = _ink.at(dark, strong);
            Widget? middle, line;
            if (title != null && (bar.smallTitle || !bar.large)) {
              middle = Semantics(
                header: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: over == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: subtitle == null ? 17 : 15,
                        fontWeight: FontWeight.w600,
                        height: 1.22,
                        color: ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      child: title,
                    ),
                    if (subtitle != null)
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.22,
                          color: _soft.at(dark, strong),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        child: subtitle,
                      ),
                  ],
                ),
              );
              // With a large title the small one is there only once the large one has gone; a screen reader hears the one that shows.
              if (bar.large) {
                middle = ListenableBuilder(
                  listenable: _small,
                  builder: (context, child) => ExcludeSemantics(
                    excluding: _small.value < .5,
                    child: child!,
                  ),
                  child: FadeTransition(opacity: _small, child: middle),
                );
              }
              // Where something else holds the middle, a title that isn't large has a line of its own under the buttons.
              if (!bar.smallTitle) (line, middle) = (middle, null);
            }
            final row = SizedBox(
              height: high,
              child: CustomMultiChildLayout(
                delegate: _TitleRow(
                  Directionality.of(context),
                  keep: keep,
                  from: over,
                ),
                children: [
                  if (leading.isNotEmpty)
                    LayoutId(id: #leading, child: _row(leading)),
                  if (middle != null) LayoutId(id: #title, child: middle),
                  // Where the bar goes on over a column at the page's end, its buttons lie over that column too.
                  if (bar.trailing.isNotEmpty)
                    LayoutId(
                      id: #trailing,
                      child: beyond > 0
                          ? _Lift(child: _row(bar.trailing))
                          : _row(bar.trailing),
                    ),
                ],
              ),
            );
            final large = bar.large && title != null,
                rise = math.max(_offset, 0.0);
            // The soft edge comes in over the first 8 points that go under the bar; without a controller it is always there.
            final under = bar.controller == null
                ? 1.0
                : (rise / 8).clamp(0.0, 1.0);
            // With less transparency or more contrast, what lies under the bar is blurred all but flat, scrolled or not. With more contrast alone
            // only a bar with buttons does so (over a photograph, one with buttons blurred, one with only a title not). At rest nothing lies under
            // a large title: there it comes with the first scroll, as the soft edge does.
            final dense = GlassScope.reduceTransparencyOf(context);
            final contrast =
                GlassScope.highContrastOf(context) &&
                (leading.isNotEmpty || bar.trailing.isNotEmpty);
            // Under a large title the band goes as the title does: up with the page, and pulled down it leaves the gap clear, where the
            // refresh spinner shows (nothing of the page lies there).
            final lined = line == null ? 0.0 : GlassNavigationBar.lineHeight;
            final band =
                safe.top +
                high -
                GlassBarPlace.top.height +
                GlassScrollEdge.foot +
                lined +
                (large ? math.max(_largeHigh - _offset.abs(), 0.0) : 0.0);
            // The first scroll brings the edge.
            if (bar.scrollEdge && under == 0) {
              unawaited(GlassPrograms.drawEdge(dark, band));
            }
            return DefaultTextStyle.merge(
              style: const TextStyle(decoration: TextDecoration.none),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (under > 0
                      ? bar.scrollEdge || dense || contrast
                      : !large && (dense || contrast))
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: band,
                      child: GlassScrollEdge(
                        dark: dark,
                        shown: bar.scrollEdge ? under : 0,
                        color: bar.scrollEdgeColor,
                        flat: dense || contrast,
                        lift: contrast && !dense,
                      ),
                    ),
                  Padding(
                    // The safe area is by sides, not by the way the words go: in right to left a sidebar's room is on the right.
                    padding: EdgeInsets.only(
                      top: safe.top,
                      left: side + safe.left,
                      right: side + safe.right,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // It goes up with the page, under the buttons, and fades as the small title comes.
                        if (large)
                          PositionedDirectional(
                            top: high,
                            start: 0,
                            end: keep,
                            height: _largeHigh,
                            child: LayoutBuilder(
                              builder: (context, box) => OverflowBox(
                                alignment: AlignmentDirectional.topStart,
                                maxHeight: double.infinity,
                                // Pulled down, it comes down with the page too ("Inbox" 128 to 324.67 as the list goes 196.67).
                                child: Transform.translate(
                                  offset: Offset(0, -(large ? _offset : rise)),
                                  child: ListenableBuilder(
                                    listenable: _small,
                                    builder: (context, child) =>
                                        ExcludeSemantics(
                                          excluding: _small.value >= .5,
                                          child: child!,
                                        ),
                                    child: FadeTransition(
                                      opacity: ReverseAnimation(_small),
                                      child: Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          top: pad ? 3.67 : 13.67,
                                          // On an iPad the title stands over the rows of a list: 20 in, and 16 in a narrow column.
                                          start: over != null
                                              ? over
                                              : !pad
                                              ? 0
                                              : (box.maxWidth +
                                                                keep +
                                                                2 * side <
                                                            _narrow
                                                        ? 16
                                                        : 20) -
                                                    side,
                                        ),
                                        child: Semantics(
                                          header: true,
                                          child: DefaultTextStyle.merge(
                                            style: TextStyle(
                                              fontSize: 34,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                              color: ink,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            child: title,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            row,
                            if (line != null)
                              SizedBox(
                                height: GlassNavigationBar.lineHeight,
                                child: Center(child: line),
                              ),
                            SizedBox(height: large ? _largeHigh : 10),
                          ],
                        ),
                      ],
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
}

class _TitleRow extends MultiChildLayoutDelegate {
  _TitleRow(this.way, {this.keep = 0, this.from});

  final TextDirection way;

  // Room at the end that the title keeps off, where the bar goes on over a column of its own (an inspector's); its buttons may lie there.
  final double keep;

  // Where the title starts; in the middle of the bar when null.
  final double? from;

  // How close the title comes to the buttons.
  static const gap = 8.0;

  @override
  void performLayout(Size size) {
    final rtl = way == TextDirection.rtl;
    double start = 0, end = 0;
    Size side(Object id) =>
        hasChild(id) ? layoutChild(id, BoxConstraints.loose(size)) : Size.zero;
    final lead = side(#leading), trail = side(#trailing);
    if (hasChild(#leading)) {
      positionChild(
        #leading,
        Offset(
          rtl ? size.width - lead.width : 0,
          (size.height - lead.height) / 2,
        ),
      );
    }
    if (hasChild(#trailing)) {
      positionChild(
        #trailing,
        Offset(
          rtl ? 0 : size.width - trail.width,
          (size.height - trail.height) / 2,
        ),
      );
    }
    start = math.max(lead.width == 0 ? 0 : lead.width + gap, from ?? 0);
    end = math.max(
      trail.width == 0 ? 0 : trail.width + gap,
      keep == 0 ? 0 : keep + gap,
    );
    if (hasChild(#title)) {
      final room = math.max(size.width - start - end, 0.0);
      final title = layoutChild(
        #title,
        BoxConstraints(maxWidth: room, maxHeight: size.height),
      );
      // In the middle of the bar, unless that would run into a button.
      final half = from == null ? (size.width - title.width) / 2 : start;
      var x = half
          .clamp(start, math.max(start, size.width - end - title.width))
          .toDouble();
      if (rtl) x = size.width - x - title.width;
      positionChild(#title, Offset(x, (size.height - title.height) / 2));
    }
  }

  @override
  bool shouldRelayout(_TitleRow old) =>
      old.way != way || old.keep != keep || old.from != from;
}

/// Room that grows in a [GlassToolbar], to push the groups on either side of it apart.
///
/// ```dart
/// GlassToolbar(
///   children: [
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.filter_list), semanticLabel: 'Filter', onPressed: filter)]),
///     const GlassBarSpacer(),
///     const GlassBarStatus(child: Text('Updated just now')),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.edit_square), semanticLabel: 'Compose', onPressed: compose)]),
///   ],
/// )
/// ```
class GlassBarSpacer extends StatelessWidget {
  /// Creates it.
  const GlassBarSpacer({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// Measured on Apple's.
/// Words on a toolbar's glass, such as when the page was last brought up to date: 13 points, 5 points inside the glass.
///
/// ```dart
/// const GlassBarStatus(child: Text('Updated just now'))
/// ```
class GlassBarStatus extends StatelessWidget {
  /// Shows [child] on glass.
  const GlassBarStatus({
    super.key,
    required this.child,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// Mostly a [Text].
  final Widget child;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final place = _Place.of(context) ?? GlassBarPlace.bottom;
    final shade =
        kind == GlassKind.clear &&
        (GlassScope.reduceTransparencyOf(context) ||
            GlassScope.highContrastOf(context));
    return _capped(
      context,
      Glass(
        kind: kind,
        brightness: brightness,
        child: TonesChange(
          brightness: shade ? Brightness.dark : brightness,
          builder: (context, night, _) => SizedBox(
            height: place.height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: place.edge),
              child: Center(
                widthFactor: 1,
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    color: Color.lerp(
                      const Color(0xFF000000),
                      const Color(0xFFFFFFFF),
                      night,
                    ),
                    decoration: TextDecoration.none,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar at the bottom of a screen: groups of glass buttons, 12 points apart, and words on glass. A [GlassBarSpacer] between them pushes
/// them apart; without one they stand together in the middle.
///
/// It lies 28 points from the sides and from the foot of the screen where there is a home indicator, as on an iPhone. The keyboard reaches it
/// once with Tab and moves along it with the arrows. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassToolbar(
///   children: [
///     GlassButtonGroup(items: [delete]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [move, reply]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [compose]),
///   ],
/// )
/// ```
class GlassToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const GlassToolbar({super.key, required this.children, this.semanticLabel});

  /// Its groups, words and spacers, in reading order.
  final List<Widget> children;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final row = <Widget>[];
    for (final (i, child) in children.indexed) {
      if (child is GlassBarSpacer) {
        row.add(const Spacer());
      } else {
        if (i > 0 && children[i - 1] is! GlassBarSpacer) {
          row.add(const SizedBox(width: _between));
        }
        row.add(child);
      }
    }
    final spread = children.any((child) => child is GlassBarSpacer);
    // Glass 28 from the sides, 880 to 928 of 956 with a home indicator of 34: 6 into it. Where there is none, 12 (our own choice: the
    // room between two pieces of glass).
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(
        28 + safe.left,
        0,
        28 + safe.right,
        safe.bottom > 0 ? math.max(safe.bottom - 6, 0) : _between,
      ),
      child: RawToolbar(
        semanticLabel: semanticLabel,
        child: Row(
          mainAxisAlignment: spread
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: row,
        ),
      ),
    );
    return _Place(
      place: GlassBarPlace.bottom,
      // With less transparency, what lies under the toolbar is blurred all but flat, from 12 points over its glass to the foot (868 to
      // 956); with more contrast alone it is left as it is.
      child: GlassScope.reduceTransparencyOf(context)
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  left: 0,
                  right: 0,
                  top: -_between,
                  bottom: 0,
                  child: GlassScrollEdge.backing(),
                ),
                bar,
              ],
            )
          : bar,
    );
  }
}
