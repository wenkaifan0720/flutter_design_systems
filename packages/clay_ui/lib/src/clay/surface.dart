/// Clay's material: a volume of matte clay ([ClaySurfaceDecoration]) painted by
/// [ClaySurface], puffed by a soft light inside its top-leading edge and a
/// soft shade inside its bottom-trailing edge, floating over the background on a
/// shadow in its own hue; or a well pressed into the background. Every part of
/// the look is drawn with it.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/sprites.dart';
import 'theme.dart';

/// One piece of clay: its [color], its corner [radius], how far it stands
/// from the background ([elevation]) and the moment's state ([press], [lift],
/// [focus]). Its light, its shade and its shadow come from its colour.
///
/// [elevation] is 1 for a raised part (a key, a group of rows, a card), 2
/// for one floating over the page (a dialog, a menu), 0 for one resting
/// flat on the background (a part turned off), and -1 for a well pressed into
/// the background (a field, a groove).
///
/// ```dart
/// ClaySurfaceDecoration.raised(ClayTheme.of(context).colors, radius: ClayTheme.of(context).shapeScheme.corners.large)
/// ```
typedef ClaySurfaceDecoration = ClayFace;

/// The same as [ClaySurfaceDecoration], under its old name.
@Deprecated('Use ClaySurfaceDecoration. This was deprecated in clay_ui 4.1.0.')
@immutable
class ClayFace with Diagnosticable {
  /// A surface given value by value.
  const ClayFace({
    required this.color,
    required this.shade,
    required this.light,
    this.radius = 16,
    this.elevation = 1,
    this.press = 0,
    this.lift = 0,
    this.focus = 0,
    this.focusColor = const Color(0x00000000),
    this.focusInset = 1,
    this.lightOpacity = 0.8,
    this.shadeOpacity = 0.3,
    this.shadowOpacity = 0.32,
    this.shape,
    this.side,
    this.shadows,
  });

  /// A raised volume of [color] (neutral clay when null).
  factory ClayFace.raised(
    ClayColors colors, {
    Color? color,
    double radius = 16,
  }) {
    final fill = color ?? colors.clay;
    final night = colors.brightness == Brightness.dark;
    return ClaySurfaceDecoration(
      color: fill,
      shade: colors.shadeOf(fill),
      light: colors.light,
      radius: radius,
      focusColor: _rimFor(colors, fill),
      focusInset: _rimInset(colors, fill),
      lightOpacity: night ? 0.16 : 0.85,
      shadeOpacity: night ? 0.55 : (fill == colors.clay ? 0.20 : 0.32),
      shadowOpacity: night ? 0.62 : (fill == colors.clay ? 0.26 : 0.34),
    );
  }

  /// A volume floating over the page: a dialog, a sheet, a menu.
  factory ClayFace.floating(
    ClayColors colors, {
    Color? color,
    double radius = 32,
  }) => ClaySurfaceDecoration.raised(
    colors,
    color: color,
    radius: radius,
  ).copyWith(elevation: 2);

  /// A well pressed into the background: a field, a groove, a track.
  factory ClayFace.well(ClayColors colors, {Color? color, double radius = 16}) {
    final night = colors.brightness == Brightness.dark;
    final fill = color ?? colors.well;
    return ClaySurfaceDecoration(
      color: fill,
      shade: color == null ? colors.backgroundShade : colors.shadeOf(fill),
      light: colors.light,
      radius: radius,
      elevation: -1,
      focusColor: colors.focus,
      lightOpacity: night ? 0.06 : 0.75,
      shadeOpacity: night ? 0.75 : 0.22,
      shadowOpacity: 0,
    );
  }

  /// Clay resting flat on the background: a raised part turned off.
  factory ClayFace.flat(
    ClayColors colors, {
    Color? color,
    double radius = 16,
  }) => ClaySurfaceDecoration.raised(
    colors,
    color: color,
    radius: radius,
  ).copyWith(elevation: 0.25);

  /// The clay's colour.
  final Color color;

  /// Its shade: the inner shade and the drop shadow, in its own hue.
  final Color shade;

  /// The light it catches.
  final Color light;

  /// Its corner radius; half its shorter side or more makes a stadium or a
  /// circle. A part passes its step of [ClayThemeData.shapeScheme]; 16 (the
  /// control step's own) by default.
  final double radius;

  /// How far it stands from the background: -1 a well, 0 flat, 1 raised, 2
  /// floating; any value between.
  final double elevation;

  /// How far a press has squashed it into the background, 0 to 1.
  final double press;

  /// How far it has risen toward the pointer, 0 to 1.
  final double lift;

  /// How far keyboard focus has come on, 0 to 1: the part rises a little and
  /// its border takes [focusColor].
  final double focus;

  /// The border a focused part takes.
  final Color focusColor;

  /// How far inside its edge the border runs, in logical pixels: 1, or 3 where
  /// the border is the fill's own text colour, so a band of the fill stands round it
  /// and it reads on any background.
  final double focusInset;

  /// How strong its inner light is, 0 to 1.
  final double lightOpacity;

  /// How strong its inner shade is, 0 to 1.
  final double shadeOpacity;

  /// How strong its drop shadow is, 0 to 1.
  final double shadowOpacity;

  /// Its outline, when not Clay's own corner of [radius]: any
  /// [OutlinedBorder], its light, shade and shadow following it. Corners
  /// that differ one to another take a [RoundedSuperellipseBorder], the
  /// continuous corner Clay's own is drawn with. Null, the default: Clay's
  /// own corner.
  ///
  /// ```dart
  /// decoration.copyWith(shape: const RoundedSuperellipseBorder(borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(24), bottomEnd: Radius.circular(24))))
  /// ```
  final OutlinedBorder? shape;

  /// The line round it, inside its edge; null, the theme's
  /// ([ClayThemeData.edge], none by Clay's design).
  final BorderSide? side;

  /// Shadows of an app's own, cast along the outline in place of the clay's
  /// drop shadow (its light and shade inside stay); null, the default: the
  /// clay's own, in its shade.
  ///
  /// ```dart
  /// decoration.copyWith(shadows: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 6), blurRadius: 12)])
  /// ```
  final List<BoxShadow>? shadows;

  /// How far, in logical pixels, a press or a lift moves the surface: a press
  /// sinks it 1.5 into the background, whatever lifted it first.
  double get travel =>
      elevation > 0 ? 1.5 * press - 1.0 * (lift + focus) * (1 - press) : 0;

  /// A copy with the given values changed.
  ClaySurfaceDecoration copyWith({
    Color? color,
    Color? shade,
    Color? light,
    double? radius,
    double? elevation,
    double? press,
    double? lift,
    double? focus,
    Color? focusColor,
    double? focusInset,
    double? lightOpacity,
    double? shadeOpacity,
    double? shadowOpacity,
    OutlinedBorder? shape,
    BorderSide? side,
    List<BoxShadow>? shadows,
  }) => ClaySurfaceDecoration(
    color: color ?? this.color,
    shade: shade ?? this.shade,
    light: light ?? this.light,
    radius: radius ?? this.radius,
    elevation: elevation ?? this.elevation,
    press: press ?? this.press,
    lift: lift ?? this.lift,
    focus: focus ?? this.focus,
    focusColor: focusColor ?? this.focusColor,
    focusInset: focusInset ?? this.focusInset,
    lightOpacity: lightOpacity ?? this.lightOpacity,
    shadeOpacity: shadeOpacity ?? this.shadeOpacity,
    shadowOpacity: shadowOpacity ?? this.shadowOpacity,
    shape: shape ?? this.shape,
    side: side ?? this.side,
    shadows: shadows ?? this.shadows,
  );

  /// This surface moulded in [color] instead, its shade following ([colors]
  /// derive it).
  ClaySurfaceDecoration tinted(ClayColors colors, Color color) => copyWith(
    color: color,
    shade: colors.shadeOf(color),
    focusColor: _rimFor(colors, color),
    focusInset: _rimInset(colors, color),
  );

  /// Between [a] and [b].
  static ClaySurfaceDecoration lerp(
    ClaySurfaceDecoration a,
    ClaySurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b)) return a;
    // A pill can have an unbounded radius until the painter knows its size.
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return ClaySurfaceDecoration(
      color: c(a.color, b.color),
      shade: c(a.shade, b.shade),
      light: c(a.light, b.light),
      radius: l(a.radius, b.radius),
      elevation: l(a.elevation, b.elevation),
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
      focus: l(a.focus, b.focus),
      focusColor: c(a.focusColor, b.focusColor),
      focusInset: l(a.focusInset, b.focusInset),
      lightOpacity: l(a.lightOpacity, b.lightOpacity),
      shadeOpacity: l(a.shadeOpacity, b.shadeOpacity),
      shadowOpacity: l(a.shadowOpacity, b.shadowOpacity),
      shape: _lerpShape(a, b, t),
      side: a.side == null && b.side == null
          ? null
          : BorderSide.lerp(
              a.side ?? BorderSide.none,
              b.side ?? BorderSide.none,
              t,
            ),
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  // Between two outlines; Clay's own corner of a radius is a continuous
  // corner of it on the way.
  static OutlinedBorder? _lerpShape(
    ClaySurfaceDecoration a,
    ClaySurfaceDecoration b,
    double t,
  ) {
    if (a.shape == null && b.shape == null) return null;
    // Keep the outline and its radius together when either is a pill.
    if (!a.radius.isFinite || !b.radius.isFinite) {
      return t < 0.5 ? a.shape : b.shape;
    }
    if (t == 0) return a.shape;
    if (t == 1) return b.shape;
    OutlinedBorder own(ClaySurfaceDecoration f) =>
        f.shape ??
        RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(f.radius),
        );
    final between = ShapeBorder.lerp(own(a), own(b), t);
    return between is OutlinedBorder ? between : (t < 0.5 ? a.shape : b.shape);
  }

  @override
  bool operator ==(Object other) =>
      other is ClaySurfaceDecoration &&
      other.color == color &&
      other.shade == shade &&
      other.light == light &&
      other.radius == radius &&
      other.elevation == elevation &&
      other.press == press &&
      other.lift == lift &&
      other.focus == focus &&
      other.focusColor == focusColor &&
      other.focusInset == focusInset &&
      other.lightOpacity == lightOpacity &&
      other.shadeOpacity == shadeOpacity &&
      other.shadowOpacity == shadowOpacity &&
      other.shape == shape &&
      other.side == side &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    color,
    shade,
    light,
    radius,
    elevation,
    press,
    lift,
    focus,
    focusColor,
    focusInset,
    lightOpacity,
    shadeOpacity,
    shadowOpacity,
    shape,
    side,
    shadows == null ? null : Object.hashAll(shadows!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('shade', shade))
      ..add(DoubleProperty('radius', radius))
      ..add(DoubleProperty('elevation', elevation))
      ..add(DoubleProperty('press', press, defaultValue: 0.0))
      ..add(DoubleProperty('lift', lift, defaultValue: 0.0))
      ..add(DoubleProperty('focus', focus, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(DiagnosticsProperty<BorderSide>('side', side, defaultValue: null));
  }
}

/// The corner radius a part takes from a style's `shape` slot: a rounded
/// superellipse's, a rounded rectangle's or a continuous rectangle's top
/// corner, a pill for a stadium or a circle, else [fallback]. Clay's own
/// outline is always a rounded superellipse; a shape gives it its radius.
///
/// ```dart
/// clayRadiusOf(const StadiumBorder(), 16)
/// ```
double clayRadiusOf(OutlinedBorder? shape, double fallback) {
  BorderRadiusGeometry? corners;
  switch (shape) {
    case null:
      return fallback;
    case StadiumBorder() || CircleBorder():
      return double.infinity;
    case RoundedSuperellipseBorder(:final borderRadius):
      corners = borderRadius;
    case RoundedRectangleBorder(:final borderRadius):
      corners = borderRadius;
    case ContinuousRectangleBorder(:final borderRadius):
      // A continuous rectangle's radius bends over about twice the run.
      return borderRadius.resolve(TextDirection.ltr).topLeft.x / 2;
    default:
      return fallback;
  }
  return corners.resolve(TextDirection.ltr).topLeft.x;
}

/// The clay a chosen part is moulded in when it is not the screen's one
/// action (a chip turned on, a toggle held on): in light mode the clay warmed toward
/// the accent; in dark mode the clay lifted toward the light, barely warm (a
/// night accent mixed in turns maroon, which reads as an error), apart from
/// the clay beside it, with the text colour reading on it, in light and dark mode.
///
/// ```dart
/// clayChosenFill(ClayTheme.of(context).colors)
/// ```
Color clayChosenFill(ClayColors colors) => colors.brightness == Brightness.dark
    ? Color.lerp(
        Color.lerp(colors.clay, colors.text, 0.22)!,
        colors.accent,
        0.05,
      )!
    : Color.lerp(colors.clay, colors.accent, 0.24)!;

/// Whether [fill] is one of the palette's strong colours (the accent, the
/// danger, the success, the inverse), or in dark mode the pale ball a slider and
/// a switch roll, on which the focus colour, itself strong and in dark mode as
/// pale, would sink: a part of such a fill takes its text's text colour as its border.
bool _strongFill(ClayColors colors, Color fill) =>
    fill == colors.accent ||
    fill == colors.danger ||
    fill == colors.success ||
    fill == colors.inverse ||
    (colors.brightness == Brightness.dark && fill == colors.knob);

/// The border a focused part of [fill] takes: the look's focus colour, or on a
/// strong fill the fill's own text colour.
Color _rimFor(ClayColors colors, Color fill) =>
    _strongFill(colors, fill) ? colors.onColor(fill) : colors.focus;

/// How far inside the edge of a part of [fill] its border runs: 3 px where the
/// border is the fill's text colour (beside a dark night background a dark border at the edge
/// would read as the edge itself), else 1.
double _rimInset(ClayColors colors, Color fill) =>
    _strongFill(colors, fill) ? 3 : 1;

/// A volume of clay drawn as [decoration], holding [child] on its surface. Its shadow
/// and light are painted from cached masks, so a scroll or a press never
/// blurs anything anew. The child moves with the surface when it is pressed.
///
/// ```dart
/// ClaySurface(decoration: ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), child: const SizedBox(width: 120, height: 48))
/// ```
class ClaySurface extends StatelessWidget {
  /// [child] on a volume of [decoration].
  const ClaySurface({
    super.key,
    ClaySurfaceDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
    ClaySurfaceDecoration? face,
    this.child,
    this.clipBehavior = Clip.none,
  }) : assert((decoration ?? face) != null, 'ClaySurface needs decoration.'),
       decoration =
           decoration ??
           face ??
           const ClaySurfaceDecoration(
             color: Color(0x00000000),
             shade: Color(0x00000000),
             light: Color(0x00000000),
           );

  /// The clay.
  final ClaySurfaceDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
  ClaySurfaceDecoration get face => decoration;

  /// What sits on it.
  final Widget? child;

  /// Whether [child] is cut to the clay's outline (a picture on a card).
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.maybeOf(context);
    // How the theme cuts a corner; Clay's own is continuous.
    final corners =
        theme?.shapeScheme.corners.style ?? RawCornerStyle.continuous;
    Widget? content = child;
    if (content != null && clipBehavior != Clip.none) {
      content = ClipPath(
        clipper: _ShapeClip(
          decoration.radius,
          decoration.shape,
          Directionality.maybeOf(context),
          corners,
        ),
        clipBehavior: clipBehavior,
        child: content,
      );
    }
    // The theme's depth deepens or flattens the relief: its shadow, its
    // light and shade, and how far a press sinks. It moves in sixteenths,
    // so a theme change on its way across reuses the cached masks.
    final depth = ((theme?.shapeScheme.depth ?? 1) * 16).roundToDouble() / 16;
    final press = theme?.press ?? ClayPress.sink;
    final sinks = press == ClayPress.sink;
    // Only a sinking press moves the part down; a lift moves it up whatever.
    final travel =
        (sinks ? decoration.travel : decoration.copyWith(press: 0).travel) *
        depth;
    if (content != null && travel != 0) {
      content = Transform.translate(offset: Offset(0, travel), child: content);
    }
    final direction = Directionality.maybeOf(context);
    final lit = _litFrom(
      theme?.light ?? ClayLight.topStart,
      direction ?? TextDirection.ltr,
    );
    Widget painted = _ClayPaint(
      painter: _ClayPainter(
        face: decoration,
        depth: depth,
        travel: travel,
        mirrored: lit.mirrored,
        lean: lit.lean,
        textDirection: direction,
        press: press,
        relief: theme?.relief ?? ClayRelief.standard,
        sheen: theme?.sheen ?? ClaySheen.satin,
        shadow: (theme?.shadowTint ?? ClayShadowTint.ofFill).of(
          decoration.shade,
        ),
        edge: theme?.edge ?? BorderSide.none,
        corners: corners,
        pixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 2,
      ),
      child: content,
    );
    if (press == ClayPress.squash &&
        decoration.elevation > 0 &&
        decoration.press > 0) {
      // A squash: the part shrinks a little where it stands.
      painted = Transform.scale(
        scale: 1 - 0.04 * decoration.press.clamp(0.0, 1.0),
        child: painted,
      );
    }
    return painted;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ClaySurfaceDecoration>('decoration', decoration),
    );
  }
}

/// A [CustomPaint] whose render object holds the masks while it is in the
/// tree: when the last volume of clay leaves, the masks are let go.
class _ClayPaint extends CustomPaint {
  const _ClayPaint({required super.painter, super.child});

  @override
  RenderCustomPaint createRenderObject(BuildContext context) =>
      _RenderClayPaint(painter: painter);
}

class _RenderClayPaint extends RenderCustomPaint {
  _RenderClayPaint({super.painter});

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    claySpritesHold();
  }

  @override
  void detach() {
    claySpritesRelease();
    super.detach();
  }
}

class _ShapeClip extends CustomClipper<Path> {
  const _ShapeClip(this.radius, this.shape, this.textDirection, this.corners);

  final double radius;
  final OutlinedBorder? shape;
  final TextDirection? textDirection;
  final RawCornerStyle corners;

  @override
  Path getClip(Size size) {
    final box = Offset.zero & size;
    if (shape ?? clayStyleOutline(corners, radius, size) case final shape?) {
      return shape.getOuterPath(box, textDirection: textDirection);
    }
    final path = Path();
    clayAddShape(path, box, radius);
    return path;
  }

  @override
  bool shouldReclip(_ShapeClip old) =>
      old.radius != radius ||
      old.shape != shape ||
      old.textDirection != textDirection ||
      old.corners != corners;
}

/// The outline the theme's corner [style] cuts a surface with corners of
/// [radius] to, on a box of [size]: null for Clay's own continuous corner,
/// and for a surface round end to end (its radius half its shorter side or
/// more), which stays a stadium or a circle whatever the style.
///
/// ```dart
/// clayStyleOutline(RawCornerStyle.bevel, 12, const Size(120, 40))
/// ```
OutlinedBorder? clayStyleOutline(
  RawCornerStyle style,
  double radius,
  Size size,
) {
  final r = math.max(0.0, radius);
  if (style == RawCornerStyle.continuous || clayIsRound(size, r)) return null;
  return RawCornerBorder(
    style: style,
    borderRadius: BorderRadius.all(Radius.circular(r)),
  );
}

/// [child] cut to the outline of a surface with corners of [radius] (or to
/// [shape], when a style gives the surface one), in the theme's corner style
/// as [ClaySurface] draws it: rows that stand to a slab's edge, or what
/// sits in a well, keep to its corners however an app cuts them.
///
/// ```dart
/// ClayCornerClip(radius: 20, child: Image.asset('cover.png'))
/// ```
class ClayCornerClip extends StatelessWidget {
  /// [child] cut to corners of [radius], or to [shape].
  const ClayCornerClip({
    super.key,
    required this.radius,
    this.shape,
    required this.child,
  });

  /// The corner radius of the outline.
  final double radius;

  /// The outline a style gives the surface, when it isn't a corner of
  /// [radius].
  final OutlinedBorder? shape;

  /// What is cut.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners =
        ClayTheme.maybeOf(context)?.shapeScheme.corners.style ??
        RawCornerStyle.continuous;
    if (shape == null && corners == RawCornerStyle.continuous) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(math.max(0, radius)),
        child: child,
      );
    }
    return ClipPath(
      clipper: _ShapeClip(
        math.max(0, radius),
        shape,
        Directionality.maybeOf(context),
        corners,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}

/// Light from [light], seen from the start side in [direction]: whether the
/// masks mirror (light from the end side) and which way the inner bands and
/// the glaze are cast (`lean`, a share of their offset on each axis).
///
/// The angle is taken in whole degrees, so a light swinging across reuses
/// its masks. The bands are cast about 1.4 offsets: one on each axis from a
/// corner, 1.4 straight down from the top.
({bool mirrored, Offset lean}) _litFrom(
  ClayLight light,
  TextDirection direction,
) {
  final at = light.direction.resolve(direction);
  // A light straight above (or at the centre) mirrors with the text, as
  // Clay's own did; it draws the same either way.
  final mirrored = at.x > 0 || (at.x == 0 && direction == TextDirection.rtl);
  final degrees = at.x == 0 && at.y == 0
      ? 0.0
      : (math.atan2(at.x.abs(), -at.y) * 180 / math.pi).roundToDouble();
  final angle = degrees * math.pi / 180;
  final turn = math.sin(2 * angle);
  final reach = 1.4 + (math.sqrt2 - 1.4) * turn * turn;
  double snap(double v) => (v * 1e9).roundToDouble() / 1e9;
  return (
    mirrored: mirrored,
    lean: Offset(snap(math.sin(angle) * reach), snap(math.cos(angle) * reach)),
  );
}

/// The size scale of a part's shading: a small part casts a smaller, tighter
/// shadow than a big one.
double _scaleFor(Size size) =>
    ((math.min(size.width, size.height) / 48).clamp(0.5, 1.5) * 4)
        .roundToDouble() /
    4;

class _ClayPainter extends CustomPainter {
  _ClayPainter({
    required this.face,
    required this.depth,
    required this.travel,
    required this.mirrored,
    required this.lean,
    required this.textDirection,
    required this.press,
    required this.relief,
    required this.sheen,
    required this.shadow,
    required this.edge,
    required this.corners,
    required this.pixelRatio,
  });

  final ClaySurfaceDecoration face;

  // The theme's relief, 1 by Clay's design.
  final double depth;

  // How far the face has moved down (a press) or up (a lift).
  final double travel;
  // The light from the end side: the masks mirror.
  final bool mirrored;

  // Which way the inner light and shade are cast, as a share of their
  // offset on each axis (from the start side).
  final Offset lean;

  final TextDirection? textDirection;
  final ClayPress press;
  final ClayRelief relief;
  final ClaySheen sheen;

  // The drop shadow's colour (the theme's shadow tint of the face's shade).
  final Color shadow;
  final BorderSide edge;

  // How the theme cuts a corner the face doesn't outline itself.
  final RawCornerStyle corners;
  final double pixelRatio;

  // A shadow at each whole level: (how far down, how soft, how strong).
  // It falls half its softness below the face, and is never softer than a
  // sixth of the face's short side: past that a small ball's shadow
  // spreads out as a square's would behind its round corners.
  static (double, double, double) _level(int level, double k, double side) {
    final (soft, strength) = switch (level) {
      0 => (2.0 * k, 0.55),
      1 => (9.0 * k, 1.0),
      _ => (16.0 * k, 1.0),
    };
    final blur = math.min(soft, math.max(2.0, side / 6));
    return (blur / 2, blur, strength);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final f = face;
    final whole = Offset.zero & size;
    final soft = relief.softness;
    final k = _scaleFor(size) * depth;
    final rect = whole.translate(0, travel);
    final radius = math.min(f.radius, math.min(size.width, size.height) / 2);
    final pressed = f.press.clamp(0.0, 1.0);
    final sinks = press == ClayPress.sink;
    // A press sinks the part into the ground: its shadow tightens and fades,
    // and is gone once it is all the way in. A squash only tightens it.
    final sunk = sinks
        ? pressed
        : (press == ClayPress.squash ? pressed * 0.5 : 0.0);
    // A sinking part's light and shade go as it sinks.
    final fade = sinks ? pressed : 0.0;
    final matte = sheen.kind == ClaySheenKind.matte;
    // An outline of the app's own; its line is drawn below, as the theme's.
    final outline = (f.shape ?? clayStyleOutline(corners, radius, size))
        ?.copyWith(side: BorderSide.none);
    if (f.shadows case final own?) {
      // The app's own shadows, along the outline, as given.
      for (final s in own) {
        final box = whole.shift(s.offset).inflate(s.spreadRadius);
        final paint = s.toPaint();
        if (outline != null) {
          canvas.drawPath(
            outline.getOuterPath(box, textDirection: textDirection),
            paint,
          );
        } else {
          clayDrawShape(canvas, box, radius + s.spreadRadius, paint);
        }
      }
    } else if (f.elevation > 0 && f.shadowOpacity > 0 && sunk < 1) {
      // The shadow between its two nearest levels, cross-faded: a press
      // tightens it smoothly from two cached masks.
      final e =
          (f.elevation + 0.2 * (f.lift + f.focus) * (1 - sunk) - 1.0 * sunk)
              .clamp(0.0, 2.0);
      final low = math.min(e.floor(), 1);
      final t = e - low;
      for (final (level, weight) in [(low, 1 - t), (low + 1, t)]) {
        if (weight <= 0.001) continue;
        final (down, blur, strength) = _level(
          level,
          k * soft,
          math.min(size.width, size.height),
        );
        clayPaintSprite(
          canvas,
          kind: ClaySpriteKind.drop,
          rect: whole,
          radius: radius,
          blur: blur,
          offset: down,
          color: shadow.withValues(
            alpha:
                shadow.a *
                f.shadowOpacity *
                relief.shadow *
                strength *
                weight *
                (1 - sunk),
          ),
          pixelRatio: pixelRatio,
          shape: outline,
          textDirection: textDirection,
        );
      }
    }
    if (outline == null) {
      clayDrawShape(canvas, rect, radius, Paint()..color = f.color);
    } else {
      canvas.drawPath(
        outline.getOuterPath(rect, textDirection: textDirection),
        Paint()
          ..color = f.color
          ..isAntiAlias = true,
      );
    }
    final inner =
        (math.min(size.width, size.height) * 0.09).clamp(2.0, 8.0) * depth;
    final raised = f.elevation >= 0;
    // A raised part's light and shade go as it sinks; the dent's come up
    // below. A matte face's light spreads wide and dim.
    final lightAlpha =
        f.lightOpacity *
        (raised ? 1 - fade : 1) *
        f.light.a *
        relief.light *
        (matte ? 0.35 : 1);
    final shadeAlpha =
        f.shadeOpacity * (raised ? 1 - fade : 1) * f.shade.a * relief.shade;
    canvas.save();
    if (outline == null) {
      clayClipShape(canvas, rect, radius);
    } else {
      canvas.clipPath(outline.getOuterPath(rect, textDirection: textDirection));
    }
    clayPaintSprite(
      canvas,
      kind: raised ? ClaySpriteKind.insetStart : ClaySpriteKind.insetEnd,
      rect: rect,
      radius: radius,
      blur: inner * 1.1 * soft * (matte ? 1.5 : 1),
      offset: inner,
      color: f.light.withValues(alpha: lightAlpha),
      pixelRatio: pixelRatio,
      mirrored: mirrored,
      lean: lean,
      shape: outline,
      textDirection: textDirection,
    );
    clayPaintSprite(
      canvas,
      kind: raised ? ClaySpriteKind.insetEnd : ClaySpriteKind.insetStart,
      rect: rect,
      radius: radius,
      blur: inner * (raised ? 1.25 : 0.9) * soft,
      offset: inner * (raised ? 1.1 : 0.8),
      color: f.shade.withValues(alpha: shadeAlpha),
      pixelRatio: pixelRatio,
      mirrored: mirrored,
      lean: lean,
      shape: outline,
      textDirection: textDirection,
    );
    if (raised && sinks && pressed > 0.001) {
      // Pressed, the clay dents, lit as a well is: a shade comes up inside
      // its top-leading edge, where the light was, and its lower trailing
      // lip catches the light.
      // The shade is tight to its edge (offset past its blur), so none of
      // it reaches round to the lower trailing edge; the lip's light is a
      // little, by day and by night alike.
      clayPaintSprite(
        canvas,
        kind: ClaySpriteKind.insetStart,
        rect: rect,
        radius: radius,
        blur: inner * 0.9 * soft,
        offset: inner * 1.1,
        color: f.shade.withValues(
          alpha:
              f.shade.a *
              math.min(0.6, f.shadeOpacity * 1.6) *
              pressed *
              relief.shade,
        ),
        pixelRatio: pixelRatio,
        mirrored: mirrored,
        lean: lean,
        shape: outline,
        textDirection: textDirection,
      );
      clayPaintSprite(
        canvas,
        kind: ClaySpriteKind.insetEnd,
        rect: rect,
        radius: radius,
        blur: inner * 0.9 * soft,
        offset: inner * 0.8,
        color: f.light.withValues(
          alpha:
              f.light.a *
              math.max(0.18, f.lightOpacity * 0.2) *
              pressed *
              relief.light,
        ),
        pixelRatio: pixelRatio,
        mirrored: mirrored,
        lean: lean,
        shape: outline,
        textDirection: textDirection,
      );
    }
    if (sheen.kind == ClaySheenKind.gloss && f.elevation > 0) {
      // A glaze: a band along the lit edge, following the outline (its
      // corners, its curve), bright at the edge and falling off softly
      // inward. Its depth goes with the face's corner and height, so a key
      // takes a thin band and a card one no deeper than its corner.
      final w = rect.width, h = rect.height;
      final side = math.min(w, h);
      final depth = math.min(side * 0.3, math.max(6.0, radius * 0.9));
      final inset = math.min(2.0, side * 0.06);
      // Away from the light, in the frame the canvas draws in.
      final away = Offset(mirrored ? -lean.dx : lean.dx, lean.dy);
      final unit = away / away.distance;
      final shift = unit * depth;
      final face = rect.deflate(inset);
      Path shapeAt(Rect box) {
        if (outline != null) {
          return outline.getOuterPath(box, textDirection: textDirection);
        }
        final path = Path();
        clayAddShape(path, box, math.max(0, radius - inset));
        return path;
      }

      // The face less the face moved away from the light, as the two
      // outlines filled even-odd: the moved one's own part lies past the
      // gradient's end and draws nothing. (Paths are not combined: Flutter's
      // web renderer fills some combined paths whole.)
      final band = Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(shapeAt(face), Offset.zero)
        ..addPath(shapeAt(face.shift(shift)), Offset.zero);
      // As bright as the face's own light lets it be: a glint by day, a
      // faint sheen by night.
      final alpha =
          (sheen.strength * f.lightOpacity * relief.light * (1 - fade)).clamp(
            0.0,
            1.0,
          ) *
          f.light.a;
      final reach =
          (unit.dx.abs() * face.width + unit.dy.abs() * face.height) / 2;
      final from = face.center - unit * reach;
      canvas.drawPath(
        band,
        Paint()
          ..isAntiAlias = true
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(math.max(0.5, depth * 0.18)),
          )
          ..shader = ui.Gradient.linear(
            from,
            from + shift,
            [
              f.light.withValues(alpha: alpha),
              f.light.withValues(alpha: alpha * 0.35),
              f.light.withValues(alpha: 0),
            ],
            const [0, 0.45, 1],
          ),
      );
    }
    canvas.restore();
    final line = f.side ?? edge;
    if (line.style != BorderStyle.none && line.width > 0) {
      // The face's line round the clay (else the theme's), inside its edge.
      if (outline == null) {
        clayDrawShape(
          canvas,
          rect.deflate(line.width / 2),
          math.max(0, radius - line.width / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = line.width
            ..color = line.color,
        );
      } else {
        outline
            .copyWith(
              side: line.copyWith(strokeAlign: BorderSide.strokeAlignInside),
            )
            .paint(canvas, rect, textDirection: textDirection);
      }
    }
    if (f.focus > 0.001 && f.focusColor.a > 0) {
      // The focused part's rim: a band of the focus colour 2 px wide just
      // inside its edge, concentric with it.
      final rim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = f.focusColor.withValues(alpha: f.focusColor.a * f.focus);
      if (outline == null) {
        clayDrawShape(
          canvas,
          rect.deflate(f.focusInset),
          math.max(0, radius - f.focusInset),
          rim,
        );
      } else {
        canvas.drawPath(
          outline
              .copyWith(side: BorderSide(width: f.focusInset))
              .getInnerPath(rect, textDirection: textDirection),
          rim,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ClayPainter old) =>
      old.face != face ||
      old.depth != depth ||
      old.travel != travel ||
      old.mirrored != mirrored ||
      old.lean != lean ||
      old.textDirection != textDirection ||
      old.press != press ||
      old.relief != relief ||
      old.sheen != sheen ||
      old.shadow != shadow ||
      old.edge != edge ||
      old.corners != corners ||
      old.pixelRatio != pixelRatio;
}

/// A [ClaySurface] that moves to each new [decoration] on Clay's press spring: a
/// press squashes it in, a release lets it back, focus brings its border up,
/// a new colour flows in. Under Reduce Motion it changes in a short fade.
///
/// ```dart
/// AnimatedClaySurface(decoration: ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), child: const SizedBox(width: 48, height: 48))
/// ```
class AnimatedClaySurface extends StatefulWidget {
  /// [child] on a volume moving to [decoration].
  const AnimatedClaySurface({
    super.key,
    ClaySurfaceDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
    ClaySurfaceDecoration? face,
    this.child,
    this.clipBehavior = Clip.none,
    this.stiffness,
  }) : assert(
         (decoration ?? face) != null,
         'AnimatedClaySurface needs decoration.',
       ),
       decoration =
           decoration ??
           face ??
           const ClaySurfaceDecoration(
             color: Color(0x00000000),
             shade: Color(0x00000000),
             light: Color(0x00000000),
           );

  /// The clay to arrive at.
  final ClaySurfaceDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
  ClaySurfaceDecoration get face => decoration;

  /// What sits on it.
  final Widget? child;

  /// Whether [child] is cut to the clay's outline.
  final Clip clipBehavior;

  /// The spring's stiffness (critically damped: it arrives and stops);
  /// null: the theme's press ([ClayMotion.press]).
  final double? stiffness;

  @override
  State<AnimatedClaySurface> createState() => _AnimatedClaySurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ClaySurfaceDecoration>('decoration', decoration),
    );
  }
}

class _AnimatedClaySurfaceState extends State<AnimatedClaySurface>
    with SingleTickerProviderStateMixin {
  late ClaySurfaceDecoration _from = widget.decoration;
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );

  ClaySurfaceDecoration get _now => _t.value >= 1
      ? widget.decoration
      : ClaySurfaceDecoration.lerp(_from, widget.decoration, _t.value);

  @override
  void didUpdateWidget(AnimatedClaySurface old) {
    super.didUpdateWidget(old);
    if (old.decoration == widget.decoration) return;
    _from = ClaySurfaceDecoration.lerp(_from, old.decoration, _t.value);
    _t.value = 0;
    final policy = RawMotionPolicy.of(context);
    final press = ClayTheme.of(context).motion.pressSpring;
    final damping = widget.stiffness == null ? press.dampingRatio : 1.0;
    final stiffness = widget.stiffness ?? press.stiffness;
    _t.springTo(
      1,
      policy.reduceMotion
          ? policy.effects(dampingRatio: damping, stiffness: stiffness)
          : policy.spatial(dampingRatio: damping, stiffness: stiffness),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => ClaySurface(
      decoration: _now,
      clipBehavior: widget.clipBehavior,
      child: child,
    ),
  );
}

/// A well pressed into the background holding [child]: what a field, a search, a
/// groove and a track are made of.
///
/// ```dart
/// const ClayWell(child: SizedBox(height: 48))
/// ```
class ClayWell extends StatelessWidget {
  /// [child] in a well with corners of [radius].
  const ClayWell({super.key, this.radius, this.child});

  /// The well's corner radius; null, the theme's control step
  /// ([RawCorner.medium] of [ClayThemeData.shapeScheme]).
  final double? radius;

  /// What sits in it.
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClaySurface(
    decoration: ClaySurfaceDecoration.well(
      ClayTheme.of(context).colors,
      radius: radius ?? ClayTheme.of(context).shapeScheme.corners.medium,
    ),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('radius', radius, defaultValue: null));
  }
}
