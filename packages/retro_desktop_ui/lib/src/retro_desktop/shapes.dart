import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCorners, RawCornerBorder;

import 'behavior.dart' show RetroDesktopFocusRing;

/// Retro Desktop's outline: square, or each corner cut straight across by its own amount, as the period's pixel art
/// drew a corner. The highlight and shade of a bevel are painted by the component inside it.
///
/// [cuts] gives each corner's cut as its radius's x (start and end follow the text direction with a
/// [BorderRadiusDirectional]); [RetroDesktopBorder.bevelled] cuts every corner by one amount.
///
/// ```dart
/// const RetroDesktopBorder(cuts: BorderRadius.only(topLeft: Radius.circular(4), bottomRight: Radius.circular(4)))
/// ```
@immutable
class RetroDesktopBorder extends OutlinedBorder {
  /// A border whose corners are each cut by their own amount, [cuts].
  const RetroDesktopBorder({super.side, this.cuts = BorderRadius.zero})
    : _cut = null;

  /// Creates a border with square corners.
  const RetroDesktopBorder.square({super.side})
    : cuts = BorderRadius.zero,
      _cut = null;

  /// Creates a border with every corner cut by [cut]: one is the offered bevelled form.
  const RetroDesktopBorder.bevelled({super.side, double cut = 1})
    : cuts = BorderRadius.zero,
      // ignore: prefer_initializing_formals — the named parameter keeps its public name.
      _cut = cut;

  /// Each corner's cut, as its radius's x: zero is square. Ignored when the border was made
  /// [RetroDesktopBorder.bevelled], whose one cut stands on every corner ([cut]).
  final BorderRadiusGeometry cuts;

  final double? _cut;

  /// The cut every corner takes when it is one amount ([RetroDesktopBorder.bevelled]); otherwise the top-left
  /// corner's (left to right).
  double get cut => _cut ?? cuts.resolve(TextDirection.ltr).topLeft.x;

  // Each corner's cut in [direction]: top left, top right, bottom right, bottom left.
  (double, double, double, double) _cuts(TextDirection? direction) {
    final c = _cut;
    if (c != null) return (c, c, c, c);
    final r = cuts.resolve(direction ?? TextDirection.ltr);
    return (
      math.max(0, r.topLeft.x),
      math.max(0, r.topRight.x),
      math.max(0, r.bottomRight.x),
      math.max(0, r.bottomLeft.x),
    );
  }

  bool get _square {
    final c = _cut;
    if (c != null) return c == 0;
    return cuts == BorderRadius.zero || cuts == BorderRadiusDirectional.zero;
  }

  @override
  EdgeInsetsGeometry get dimensions {
    final (a, b, c, d) = _cuts(null);
    return EdgeInsets.all(
      side.strokeInset + math.max(math.max(a, b), math.max(c, d)),
    );
  }

  @override
  RetroDesktopBorder copyWith({
    BorderSide? side,
    double? cut,
    BorderRadiusGeometry? cuts,
  }) {
    if (cuts != null) {
      return RetroDesktopBorder(side: side ?? this.side, cuts: cuts);
    }
    if (cut != null) {
      return RetroDesktopBorder.bevelled(side: side ?? this.side, cut: cut);
    }
    final c = _cut;
    return c != null
        ? RetroDesktopBorder.bevelled(side: side ?? this.side, cut: c)
        : RetroDesktopBorder(side: side ?? this.side, cuts: this.cuts);
  }

  @override
  RetroDesktopBorder scale(double t) {
    final c = _cut;
    return c != null
        ? RetroDesktopBorder.bevelled(
            side: side.scale(t),
            cut: math.max(0, c * t),
          )
        : RetroDesktopBorder(side: side.scale(t), cuts: cuts * t);
  }

  static Path _path(Rect rect, (double, double, double, double) cuts) {
    if (rect.isEmpty) {
      return Path();
    }
    final most = rect.shortestSide / 2;
    final (tl0, tr0, br0, bl0) = cuts;
    final tl = math.min(tl0, most), tr = math.min(tr0, most);
    final br = math.min(br0, most), bl = math.min(bl0, most);
    return Path()..addPolygon([
      Offset(rect.left + tl, rect.top),
      Offset(rect.right - tr, rect.top),
      Offset(rect.right, rect.top + tr),
      Offset(rect.right, rect.bottom - br),
      Offset(rect.right - br, rect.bottom),
      Offset(rect.left + bl, rect.bottom),
      Offset(rect.left, rect.bottom - bl),
      Offset(rect.left, rect.top + tl),
    ], true);
  }

  static (double, double, double, double) _map(
    (double, double, double, double) cuts,
    double Function(double) f,
  ) => (f(cuts.$1), f(cuts.$2), f(cuts.$3), f(cuts.$4));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, _cuts(textDirection));
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(
    rect.deflate(side.strokeInset),
    _map(_cuts(textDirection), (c) => math.max(0, c - side.strokeInset)),
  );
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final cuts = _cuts(textDirection);
    if (side.width == 0) {
      canvas.drawPath(
        _path(rect, cuts),
        Paint()
          ..color = side.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0
          ..isAntiAlias = false,
      );
      return;
    }
    final outer = rect.inflate(side.strokeOutset);
    final inner = rect.deflate(side.strokeInset);
    final rim = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(
        // A square stays square outside; a cut's diagonal moves by √2 − 1.
        _path(
          outer,
          _map(
            cuts,
            (c) => c == 0
                ? 0
                : (c + side.strokeOutset * (math.sqrt2 - 1)).roundToDouble(),
          ),
        ),
        Offset.zero,
      )
      ..addPath(
        _path(inner, _map(cuts, (c) => math.max(0, c - side.strokeInset))),
        Offset.zero,
      );
    canvas.drawPath(
      rim,
      Paint()
        ..color = side.color
        ..isAntiAlias = false,
    );
  }

  static RetroDesktopBorder _lerp(
    RetroDesktopBorder a,
    RetroDesktopBorder b,
    double t,
  ) {
    final side = BorderSide.lerp(a.side, b.side, t);
    if (a._cut != null && b._cut != null) {
      return RetroDesktopBorder.bevelled(
        side: side,
        cut: math.max(0, lerpDouble(a._cut, b._cut, t)!),
      );
    }
    BorderRadiusGeometry of(RetroDesktopBorder x) =>
        x._cut != null ? BorderRadius.all(Radius.circular(x._cut)) : x.cuts;
    return RetroDesktopBorder(
      side: side,
      cuts: _nonNegative(BorderRadiusGeometry.lerp(of(a), of(b), t)!),
    );
  }

  // A curve that overshoots its end (an elastic one) lerps a cut past zero: it stays at zero.
  static BorderRadiusGeometry _nonNegative(BorderRadiusGeometry r) {
    Radius c(Radius x) => Radius.elliptical(math.max(0, x.x), math.max(0, x.y));
    return switch (r) {
      BorderRadius(
        :final topLeft,
        :final topRight,
        :final bottomLeft,
        :final bottomRight,
      ) =>
        BorderRadius.only(
          topLeft: c(topLeft),
          topRight: c(topRight),
          bottomLeft: c(bottomLeft),
          bottomRight: c(bottomRight),
        ),
      BorderRadiusDirectional(
        :final topStart,
        :final topEnd,
        :final bottomStart,
        :final bottomEnd,
      ) =>
        BorderRadiusDirectional.only(
          topStart: c(topStart),
          topEnd: c(topEnd),
          bottomStart: c(bottomStart),
          bottomEnd: c(bottomEnd),
        ),
      _ => r,
    };
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is RetroDesktopBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is RetroDesktopBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopBorder &&
      other.side == side &&
      other._cuts(TextDirection.ltr) == _cuts(TextDirection.ltr) &&
      other._cuts(TextDirection.rtl) == _cuts(TextDirection.rtl);
  @override
  int get hashCode => Object.hash(side, _cuts(TextDirection.ltr));

  @override
  String toString() => _cut != null
      ? '${objectRuntimeType(this, 'RetroDesktopBorder')}.bevelled($side, cut: $_cut)'
      : _square
      ? '${objectRuntimeType(this, 'RetroDesktopBorder')}.square($side)'
      : '${objectRuntimeType(this, 'RetroDesktopBorder')}($side, cuts: $cuts)';
}

/// How a bevel is drawn: the light along the top and the start, the shade along the bottom and the end.
///
/// Platinum's is [soft]: one step [depth] wide inside a dark outline, its surface darkening when pressed. Chisel's is
/// [chiselled]: [hard], two steps each [depth] wide with no outline round them, the whole bevel turned inside out and
/// the label moved a pixel while pressed ([insetOnPress]). A [hard] bevel is the mid-90s PC's hand throughout: flat
/// surfaces, sunken fields and chosen segments, a frame of two steps round a window.
///
/// ```dart
/// const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true)
/// ```
@immutable
class RetroDesktopBevel with Diagnosticable {
  /// A bevel of [depth] logical pixels a step.
  const RetroDesktopBevel({
    this.depth = 1,
    this.hard = false,
    this.insetOnPress = false,
  });

  /// Platinum's soft one-step bevel, the default.
  static const RetroDesktopBevel soft = RetroDesktopBevel();

  /// Chisel's hard two-step bevel, pressed in.
  static const RetroDesktopBevel chiselled = RetroDesktopBevel(
    hard: true,
    insetOnPress: true,
  );

  /// Each step's width in logical pixels (the period drew 1).
  final double depth;

  /// Whether the bevel is the hard two-step kind (the mid-90s PC's), not Platinum's soft one.
  final bool hard;

  /// Whether a pressed surface turns its bevel inside out and moves its label a pixel down and toward the end.
  final bool insetOnPress;

  /// A copy with the given values replaced.
  RetroDesktopBevel copyWith({double? depth, bool? hard, bool? insetOnPress}) =>
      RetroDesktopBevel(
        depth: depth ?? this.depth,
        hard: hard ?? this.hard,
        insetOnPress: insetOnPress ?? this.insetOnPress,
      );

  /// Between [a] and [b]: the depth blends, the kind switches halfway.
  static RetroDesktopBevel lerp(
    RetroDesktopBevel a,
    RetroDesktopBevel b,
    double t,
  ) => RetroDesktopBevel(
    depth: math.max(0, lerpDouble(a.depth, b.depth, t)!),
    hard: t < .5 ? a.hard : b.hard,
    insetOnPress: t < .5 ? a.insetOnPress : b.insetOnPress,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopBevel &&
      other.depth == depth &&
      other.hard == hard &&
      other.insetOnPress == insetOnPress;
  @override
  int get hashCode => Object.hash(depth, hard, insetOnPress);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('depth', depth, defaultValue: 1))
      ..add(FlagProperty('hard', value: hard, ifTrue: 'hard'))
      ..add(
        FlagProperty(
          'insetOnPress',
          value: insetOnPress,
          ifTrue: 'inset on press',
        ),
      );
  }
}

/// What fills an active window's title bar beside its title.
enum RetroDesktopTitleFinish {
  /// Platinum's horizontal pinstripes, the bevel's light and shade a line apart.
  pinstripes,

  /// One solid band in the highlight, the title in the colour on the highlight: Chisel's.
  band,

  /// The highlight running into its lighter mid tone across the bar, the title in the colour on the highlight.
  gradient,

  /// A 50% dither of the highlight on the window's grey, one pixel a cell.
  dither,

  /// Nothing: the window's grey, the title alone.
  plain,
}

/// Where a title bar's window controls stand, and how they are drawn.
enum RetroDesktopTitleControls {
  /// Platinum's small square boxes: close at the start, zoom and fold at the end.
  boxes,

  /// Chisel's bevelled buttons, all at the end: fold, zoom, then close a step apart.
  buttons,
}

/// A window's title bar: its [finish], whether its title stands centred ([centerTitle], as Flutter's `AppBar` says it)
/// or at the start, and its [controls].
///
/// ```dart
/// const RetroDesktopTitleBar(finish: RetroDesktopTitleFinish.gradient, centerTitle: false, controls: RetroDesktopTitleControls.buttons)
/// ```
@immutable
class RetroDesktopTitleBar with Diagnosticable {
  /// A title bar; by default Platinum's.
  const RetroDesktopTitleBar({
    this.finish = RetroDesktopTitleFinish.pinstripes,
    this.centerTitle = true,
    this.controls = RetroDesktopTitleControls.boxes,
  });

  /// Platinum's: pinstripes, the title centred, the close box at the start.
  static const RetroDesktopTitleBar platinum = RetroDesktopTitleBar();

  /// Chisel's: a solid band, the title at the start, three buttons at the end.
  static const RetroDesktopTitleBar chisel = RetroDesktopTitleBar(
    finish: RetroDesktopTitleFinish.band,
    centerTitle: false,
    controls: RetroDesktopTitleControls.buttons,
  );

  /// What fills the active bar beside the title.
  final RetroDesktopTitleFinish finish;

  /// Whether the title stands on the bar's middle; at the start when false.
  final bool centerTitle;

  /// The window's controls.
  final RetroDesktopTitleControls controls;

  /// The same as [highlighted].
  @Deprecated('Use highlighted. This was deprecated in retro_desktop_ui 4.1.0.')
  bool get lit => highlighted;

  /// Whether the active bar is filled with the highlight, so its title takes the colour on the highlight.
  bool get highlighted =>
      finish == RetroDesktopTitleFinish.band ||
      finish == RetroDesktopTitleFinish.gradient;

  /// A copy with the given values replaced.
  RetroDesktopTitleBar copyWith({
    RetroDesktopTitleFinish? finish,
    bool? centerTitle,
    RetroDesktopTitleControls? controls,
  }) => RetroDesktopTitleBar(
    finish: finish ?? this.finish,
    centerTitle: centerTitle ?? this.centerTitle,
    controls: controls ?? this.controls,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopTitleBar &&
      other.finish == finish &&
      other.centerTitle == centerTitle &&
      other.controls == controls;
  @override
  int get hashCode => Object.hash(finish, centerTitle, controls);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RetroDesktopTitleFinish>('finish', finish))
      ..add(
        FlagProperty(
          'centerTitle',
          value: centerTitle,
          ifTrue: 'centred',
          ifFalse: 'at the start',
        ),
      )
      ..add(EnumProperty<RetroDesktopTitleControls>('controls', controls));
  }
}

/// The busy pointer a spinning progress draws (`RetroDesktopCircularProgressIndicator` with no value).
enum RetroDesktopBusyMark {
  /// Platinum's wristwatch, its long hand ticking round in twelve steps.
  watch,

  /// Chisel's hourglass, its sand running through and turning again.
  hourglass,
}

/// Where a scroll bar's arrows stand.
enum RetroDesktopScrollArrows {
  /// One at each end of the track, as the period's two desktops drew them.
  split,

  /// Both together at the track's far end (the bottom, or the end), as the workstations drew them.
  together,

  /// None: the track and its thumb alone, the default (the keys, the wheel and the track's page press scroll).
  none,
}

/// Which late-90s desktop the parts draw: a bundle of the period's choices, which every part reads through the theme.
/// [platinum] (the late-90s desktop) is the default, [chisel] (the mid-90s PC) the other the period offered; an app
/// builds its own, or overrides one choice on the theme (`RetroDesktopThemeData(bevel: ...)`).
///
/// ```dart
/// RetroDesktopAppearance.platinum.copyWith(titleBar: RetroDesktopTitleBar.chisel)
/// ```
@immutable
class RetroDesktopAppearance with Diagnosticable {
  /// An appearance of the given choices.
  const RetroDesktopAppearance({
    required this.name,
    this.shapes = RetroDesktopShapes.platinum,
    this.bevel = RetroDesktopBevel.soft,
    this.focus = RetroDesktopFocusRing.platinum,
    this.titleBar = RetroDesktopTitleBar.platinum,
    this.busy = RetroDesktopBusyMark.watch,
    this.scrollArrows = RetroDesktopScrollArrows.none,
  });

  /// The mid-90s PC: square corners everywhere, a hard two-step bevel (light above and toward the start, dark below
  /// and toward the end; fields sunk the other way), a pressed surface that inverts its bevel and moves its label one
  /// pixel, a dotted focus rectangle inside the surface, an hourglass, and a solid title bar with the title at its start
  /// and square buttons at its end.
  static const RetroDesktopAppearance chisel = RetroDesktopAppearance(
    name: 'chisel',
    shapes: RetroDesktopShapes.chisel,
    bevel: RetroDesktopBevel.chiselled,
    focus: RetroDesktopFocusRing.chisel,
    titleBar: RetroDesktopTitleBar.chisel,
    busy: RetroDesktopBusyMark.hourglass,
  );

  /// The late-90s platinum desktop, the default: grey plates in a one-pixel dark outline round a soft one-step bevel,
  /// push buttons and popups in a small rounded rectangle, windows and fields square, a pressed surface that darkens
  /// without moving, a two-pixel focus ring outside the part in the accent, a wristwatch, and a pinstriped title bar
  /// with the title centred and a close box at its start.
  static const RetroDesktopAppearance platinum = RetroDesktopAppearance(
    name: 'platinum',
  );

  /// The period's two, Chisel first.
  static const List<RetroDesktopAppearance> values = [chisel, platinum];

  /// The appearance's name, for a picker and for diagnostics.
  final String name;

  /// The outlines by role.
  final RetroDesktopShapes shapes;

  /// The bevel every raised and sunken surface draws.
  final RetroDesktopBevel bevel;

  /// The keyboard focus ring; its colour, when it gives none, the theme's.
  final RetroDesktopFocusRing focus;

  /// A window's title bar.
  final RetroDesktopTitleBar titleBar;

  /// The busy pointer.
  final RetroDesktopBusyMark busy;

  /// Where a scroll bar's arrows stand.
  final RetroDesktopScrollArrows scrollArrows;

  /// A copy with the given choices replaced.
  RetroDesktopAppearance copyWith({
    String? name,
    RetroDesktopShapes? shapes,
    RetroDesktopBevel? bevel,
    RetroDesktopFocusRing? focus,
    RetroDesktopTitleBar? titleBar,
    RetroDesktopBusyMark? busy,
    RetroDesktopScrollArrows? scrollArrows,
  }) => RetroDesktopAppearance(
    name: name ?? this.name,
    shapes: shapes ?? this.shapes,
    bevel: bevel ?? this.bevel,
    focus: focus ?? this.focus,
    titleBar: titleBar ?? this.titleBar,
    busy: busy ?? this.busy,
    scrollArrows: scrollArrows ?? this.scrollArrows,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopAppearance &&
      other.name == name &&
      other.shapes == shapes &&
      other.bevel == bevel &&
      other.focus == focus &&
      other.titleBar == titleBar &&
      other.busy == busy &&
      other.scrollArrows == scrollArrows;
  @override
  int get hashCode =>
      Object.hash(name, shapes, bevel, focus, titleBar, busy, scrollArrows);

  @override
  String toStringShort() => 'RetroDesktopAppearance($name)';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DiagnosticsProperty<RetroDesktopShapes>('shapes', shapes))
      ..add(DiagnosticsProperty<RetroDesktopBevel>('bevel', bevel))
      ..add(DiagnosticsProperty<RetroDesktopFocusRing>('focus', focus))
      ..add(DiagnosticsProperty<RetroDesktopTitleBar>('titleBar', titleBar))
      ..add(EnumProperty<RetroDesktopBusyMark>('busy', busy))
      ..add(
        EnumProperty<RetroDesktopScrollArrows>('scrollArrows', scrollArrows),
      );
  }
}

/// The outlines a part takes by role, read by every part drawn in the look's hand
/// (`RetroDesktopTheme.of(context).shapes`). Each appearance brings its own ([RetroDesktopShapes.platinum],
/// [RetroDesktopShapes.chisel]); an app gives the theme its own (`RetroDesktopThemeData(shapes: ...)`), and a component
/// theme or a part's `style:` sets one part's.
///
/// Any [OutlinedBorder] draws as given: a [RetroDesktopBorder]'s stairs and cuts stay on the pixel grid, a round or a
/// stadium is drawn smooth (off the period's grid, the app's call).
///
/// ```dart
/// RetroDesktopShapes.platinum.copyWith(button: const StadiumBorder())
/// ```
@immutable
class RetroDesktopShapes with Diagnosticable {
  /// Outlines by role; each left out is square ([RetroDesktopBorder.square]), [button] is [small] and [radio] a circle.
  const RetroDesktopShapes({
    this.small = const RetroDesktopBorder.square(),
    this.medium = const RetroDesktopBorder.square(),
    this.large = const RetroDesktopBorder.square(),
    this.full = const RetroDesktopBorder.square(),
    OutlinedBorder? button,
    this.radio = const CircleBorder(),
  }) : _buttonShape = button;

  /// The Platinum appearance (the late-90s desktop): push buttons, popups and the ends of a segmented row in a 4 px
  /// rounded rectangle; fields, checkboxes, cards, windows and marks square.
  static const RetroDesktopShapes platinum = RetroDesktopShapes(
    button: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
  );

  /// The Chisel appearance (the mid-90s PC): square everywhere.
  static const RetroDesktopShapes chisel = RetroDesktopShapes();

  /// The outlines [appearance] draws: its [RetroDesktopAppearance.shapes].
  static RetroDesktopShapes forAppearance(RetroDesktopAppearance appearance) =>
      appearance.shapes;

  /// A control's corners.
  final OutlinedBorder small;

  /// A frame's corners.
  final OutlinedBorder medium;

  /// A window's corners.
  final OutlinedBorder large;

  /// A capsule's or a compact mark's corners.
  final OutlinedBorder full;

  final OutlinedBorder? _buttonShape;

  /// Push buttons, popups, icon buttons, chips and a segmented row's ends:
  /// the parts a desktop drew as buttons. [small] unless given.
  OutlinedBorder get button => _buttonShape ?? small;

  /// Exclusive-choice controls: a circle in both appearances.
  final OutlinedBorder radio;

  /// The radius a corner step ([RawCorner]) of a style's `corners` draws in this look: none 0, extraSmall 2,
  /// small 4 (Platinum's button), medium 6, large 8, extraLarge 12; full is half the shorter side.
  static double cornerRadius(RawCorner step) => switch (step) {
    RawCorner.none => 0,
    RawCorner.extraSmall => 2,
    RawCorner.small => 4,
    RawCorner.medium => 6,
    RawCorner.large => 8,
    RawCorner.extraLarge => 12,
    RawCorner.full => double.infinity,
  };

  /// The outline a part draws: [shape] (its `style:`'s or its component theme's) as given, else [fallback] (the part's
  /// own); then each corner [corners] gives takes that step ([cornerRadius]), a [RetroDesktopBorder] cut on that
  /// corner, any other outline rounded there. Nothing is held to the period's grid: the app's outline is drawn as it
  /// is.
  ///
  /// ```dart
  /// RetroDesktopTheme.of(context).shapes.styled(null, RetroDesktopTheme.of(context).shapes.button, corners: const RawCorners(topStart: RawCorner.large))
  /// ```
  OutlinedBorder styled(
    OutlinedBorder? shape,
    OutlinedBorder fallback, {
    BorderRadiusGeometry? radius,
    RawCorners? corners,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    // A shape wins over a radius, a radius over corners (RawStyle's order).
    if (shape == null && radius != null) return withRadius(fallback, radius);
    final drawn = shape ?? fallback;
    if (corners == null || corners.isEmpty) return drawn;
    return withCorners(drawn, corners, textDirection: textDirection);
  }

  /// [outline] with each corner's radius from [radius], in its own corner style: a [RetroDesktopBorder] cut by it, a
  /// [RoundedRectangleBorder] or a [RawCornerBorder] keeping its corner styles, any other outline a rounded rectangle.
  static OutlinedBorder withRadius(
    OutlinedBorder outline,
    BorderRadiusGeometry radius,
  ) => switch (outline) {
    RetroDesktopBorder() => RetroDesktopBorder(
      side: outline.side,
      cuts: radius,
    ),
    RoundedRectangleBorder() => outline.copyWith(borderRadius: radius),
    RawCornerBorder() => outline.copyWith(borderRadius: radius, full: false),
    _ => RoundedRectangleBorder(side: outline.side, borderRadius: radius),
  };

  /// [outline] with each corner [corners] gives at that step ([cornerRadius]); the others keep [outline]'s own. A
  /// [RetroDesktopBorder] is cut on those corners; a [RoundedRectangleBorder] rounded; any other outline becomes a
  /// rounded rectangle with those corners (its own taken as square).
  static OutlinedBorder withCorners(
    OutlinedBorder outline,
    RawCorners corners, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    // Start and end follow the text direction.
    final (RawCorner? tl, RawCorner? tr, RawCorner? bl, RawCorner? br) = rtl
        ? (
            corners.topEnd,
            corners.topStart,
            corners.bottomEnd,
            corners.bottomStart,
          )
        : (
            corners.topStart,
            corners.topEnd,
            corners.bottomStart,
            corners.bottomEnd,
          );
    Radius at(RawCorner? step, Radius own) =>
        step == null ? own : Radius.circular(cornerRadius(step));
    switch (outline) {
      case RetroDesktopBorder():
        final (a, b, c, d) = outline._cuts(textDirection);
        return RetroDesktopBorder(
          side: outline.side,
          cuts: BorderRadius.only(
            topLeft: at(tl, Radius.circular(a)),
            topRight: at(tr, Radius.circular(b)),
            bottomRight: at(br, Radius.circular(c)),
            bottomLeft: at(bl, Radius.circular(d)),
          ),
        );
      case RoundedRectangleBorder(:final borderRadius):
        final r = borderRadius.resolve(textDirection);
        return outline.copyWith(
          borderRadius: BorderRadius.only(
            topLeft: at(tl, r.topLeft),
            topRight: at(tr, r.topRight),
            bottomRight: at(br, r.bottomRight),
            bottomLeft: at(bl, r.bottomLeft),
          ),
        );
      // An app's corner border keeps its corner styles; a stadium stays round.
      case RawCornerBorder(full: true):
        return outline;
      case RawCornerBorder(:final borderRadius):
        final r = borderRadius.resolve(textDirection);
        return outline.copyWith(
          borderRadius: BorderRadius.only(
            topLeft: at(tl, r.topLeft),
            topRight: at(tr, r.topRight),
            bottomRight: at(br, r.bottomRight),
            bottomLeft: at(bl, r.bottomLeft),
          ),
        );
      default:
        return RoundedRectangleBorder(
          side: outline.side,
          borderRadius: BorderRadius.only(
            topLeft: at(tl, Radius.zero),
            topRight: at(tr, Radius.zero),
            bottomRight: at(br, Radius.zero),
            bottomLeft: at(bl, Radius.zero),
          ),
        );
    }
  }

  /// [shape] held to the period's outlines on the pixel grid, [fallback] when there is none: a helper for an app that
  /// wants its own outline kept to the look's grid (the parts no longer call it). A [RetroDesktopBorder] keeps its
  /// cuts, rounded to whole pixels and at most 2; a circle stays a circle; a rounded rectangle keeps its own corners,
  /// on whole pixels, where this set rounds its buttons (Platinum: up to 8) and goes square where it doesn't (Chisel);
  /// a radius past 8 keeps [fallback]. Any other outline (a stadium, a superellipse) keeps [fallback] too. The side is
  /// kept, at most 2 wide.
  ///
  /// ```dart
  /// RetroDesktopTheme.of(context).shapes.onGrid(const StadiumBorder(), RetroDesktopTheme.of(context).shapes.small)
  /// ```
  OutlinedBorder onGrid(OutlinedBorder? shape, OutlinedBorder fallback) {
    if (shape == null) return fallback;
    final side = shape.side.width > 2
        ? shape.side.copyWith(width: 2)
        : shape.side;
    switch (shape) {
      case RetroDesktopBorder():
        double grid(double c) => c.roundToDouble().clamp(0, 2);
        final c = shape._cut;
        if (c != null) {
          return RetroDesktopBorder.bevelled(side: side, cut: grid(c));
        }
        final (a, b, d, e) = shape._cuts(TextDirection.ltr);
        return RetroDesktopBorder(
          side: side,
          cuts: BorderRadius.only(
            topLeft: Radius.circular(grid(a)),
            topRight: Radius.circular(grid(b)),
            bottomRight: Radius.circular(grid(d)),
            bottomLeft: Radius.circular(grid(e)),
          ),
        );
      case CircleBorder():
        return shape.copyWith(side: side);
      case RoundedRectangleBorder(:final borderRadius):
        final r = borderRadius.resolve(TextDirection.ltr);
        final corners = [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
        if (corners.every((c) => c.x <= .5 && c.y <= .5)) {
          return RetroDesktopBorder.square(side: side);
        }
        if (corners.any((c) => c.x > 8 || c.y > 8)) {
          return fallback.copyWith(side: side);
        }
        if (button is! RoundedRectangleBorder) {
          return RetroDesktopBorder.square(side: side);
        }
        bool whole(double v) => v == v.roundToDouble();
        if (corners.every((c) => whole(c.x) && whole(c.y))) {
          return shape.copyWith(side: side);
        }
        Radius snap(Radius c) => Radius.circular(c.x.roundToDouble());
        return shape.copyWith(
          side: side,
          borderRadius: BorderRadius.only(
            topLeft: snap(r.topLeft),
            topRight: snap(r.topRight),
            bottomLeft: snap(r.bottomLeft),
            bottomRight: snap(r.bottomRight),
          ),
        );
      default:
        return fallback.copyWith(side: side);
    }
  }

  /// The radius supported by Flutter's narrow scrollbar track.
  Radius get scrollbarTrackRadius => switch (full) {
    StadiumBorder() || CircleBorder() => const Radius.circular(3),
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(TextDirection.ltr).topLeft,
    final RetroDesktopBorder b => Radius.circular(b.cut),
    _ => Radius.zero,
  };

  /// The concentric outline inside [outline], without a second border.
  /// Rounded radii lose exactly the inset; a 45° pixel cut moves by the inset
  /// times (√2 − 1), as its diagonal does, to whole pixels; capsules and circles stay.
  static OutlinedBorder inset(
    OutlinedBorder outline,
    double amount, {
    TextDirection textDirection = TextDirection.ltr,
  }) => _offset(outline, -amount, textDirection);

  /// The concentric outline [amount] outside [outline], without a border:
  /// a focus ring's shape (radius plus the gap) around a part.
  static OutlinedBorder outset(
    OutlinedBorder outline,
    double amount, {
    TextDirection textDirection = TextDirection.ltr,
  }) => _offset(outline, amount, textDirection);

  /// [inner] unless its rounded corners have shrunk below [minimum]'s, then
  /// [minimum]: a highlight set well inside a rounded surface (a menu item)
  /// keeps the family's control corners rather than going square. Square and
  /// cut families are left as they are: their menus select in square bars.
  static OutlinedBorder atLeast(
    OutlinedBorder inner,
    OutlinedBorder minimum, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    if (inner is! RoundedRectangleBorder ||
        minimum is! RoundedRectangleBorder) {
      return inner;
    }
    final have = inner.borderRadius.resolve(textDirection);
    final want = minimum.borderRadius.resolve(textDirection);
    Radius most(Radius a, Radius b) =>
        Radius.elliptical(math.max(a.x, b.x), math.max(a.y, b.y));
    return inner.copyWith(
      side: BorderSide.none,
      borderRadius: BorderRadius.only(
        topLeft: most(have.topLeft, want.topLeft),
        topRight: most(have.topRight, want.topRight),
        bottomLeft: most(have.bottomLeft, want.bottomLeft),
        bottomRight: most(have.bottomRight, want.bottomRight),
      ),
    );
  }

  /// [outline] with square bottom corners: a part set on the screen's foot
  /// (a sheet) keeps its family at the top and meets the edge flush.
  static OutlinedBorder topOnly(
    OutlinedBorder outline, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    if (outline is! RoundedRectangleBorder) return outline;
    final r = outline.borderRadius.resolve(textDirection);
    return outline.copyWith(
      borderRadius: BorderRadius.only(topLeft: r.topLeft, topRight: r.topRight),
    );
  }

  static OutlinedBorder _offset(
    OutlinedBorder outline,
    double amount,
    TextDirection textDirection,
  ) {
    if (outline is RoundedRectangleBorder) {
      final radius = outline.borderRadius.resolve(textDirection);
      Radius move(Radius value) => value == Radius.zero
          ? Radius.zero
          : Radius.elliptical(
              math.max(0, value.x + amount),
              math.max(0, value.y + amount),
            );
      return outline.copyWith(
        side: BorderSide.none,
        borderRadius: BorderRadius.only(
          topLeft: move(radius.topLeft),
          topRight: move(radius.topRight),
          bottomLeft: move(radius.bottomLeft),
          bottomRight: move(radius.bottomRight),
        ),
      );
    }
    if (outline is RetroDesktopBorder) {
      if (outline._square) return outline.copyWith(side: BorderSide.none);
      // Whole pixels: each cut is drawn on the pixel grid.
      double move(double c) => c == 0
          ? 0
          : math.max(0, (c + amount * (math.sqrt2 - 1)).roundToDouble());
      final c = outline._cut;
      if (c != null) {
        return RetroDesktopBorder.bevelled(cut: move(c));
      }
      final (tl, tr, br, bl) = outline._cuts(textDirection);
      return RetroDesktopBorder(
        cuts: BorderRadius.only(
          topLeft: Radius.circular(move(tl)),
          topRight: Radius.circular(move(tr)),
          bottomRight: Radius.circular(move(br)),
          bottomLeft: Radius.circular(move(bl)),
        ),
      );
    }
    return outline.copyWith(side: BorderSide.none);
  }

  /// A copy with the given outlines replaced.
  RetroDesktopShapes copyWith({
    OutlinedBorder? small,
    OutlinedBorder? medium,
    OutlinedBorder? large,
    OutlinedBorder? full,
    OutlinedBorder? button,
    OutlinedBorder? radio,
  }) => RetroDesktopShapes(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    full: full ?? this.full,
    button: button ?? _buttonShape,
    radio: radio ?? this.radio,
  );

  /// Between [a] and [b], outline by outline ([OutlinedBorder.lerp]).
  static RetroDesktopShapes lerp(
    RetroDesktopShapes a,
    RetroDesktopShapes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    OutlinedBorder mix(OutlinedBorder x, OutlinedBorder y) =>
        OutlinedBorder.lerp(x, y, t) ?? (t < .5 ? x : y);
    return RetroDesktopShapes(
      small: mix(a.small, b.small),
      medium: mix(a.medium, b.medium),
      large: mix(a.large, b.large),
      full: mix(a.full, b.full),
      button: a._buttonShape == null && b._buttonShape == null
          ? null
          : mix(a.button, b.button),
      radio: mix(a.radio, b.radio),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopShapes &&
      other.small == small &&
      other.medium == medium &&
      other.large == large &&
      other.full == full &&
      other.button == button &&
      other.radio == radio;
  @override
  int get hashCode => Object.hash(small, medium, large, full, button, radio);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OutlinedBorder>('small', small))
      ..add(DiagnosticsProperty<OutlinedBorder>('medium', medium))
      ..add(DiagnosticsProperty<OutlinedBorder>('large', large))
      ..add(DiagnosticsProperty<OutlinedBorder>('full', full))
      ..add(DiagnosticsProperty<OutlinedBorder>('button', button))
      ..add(DiagnosticsProperty<OutlinedBorder>('radio', radio));
  }
}
