/// Studio's material: anodised metal and glass in three depths under one light
/// from the top, the indicator lamp, the readout window, the machined groove
/// and the engraved legend. Every Studio part is drawn with [StudioSurface];
/// a part that changes with its states draws [AnimatedStudioSurface], which
/// moves from one [StudioDecoration] to the next on a spring.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/segments.dart';
import 'signature.dart';
import 'component_themes.dart';
import 'parts/brush.dart';
import 'parts/corners.dart';
import 'theme.dart';
import 'lettering.dart';

/// Where a surface stands under the light: set into the metal, flush with
/// it, or standing proud of it.
enum StudioDepth {
  /// Set into the metal: a field's glass, a display, a slot, a recess. Shadow
  /// falls inside from its top edge; its lower lip catches the light.
  sunk,

  /// Flush: a panel module, a bar. Its top edge catches the light.
  level,

  /// Standing proud: a key, a cap, a knob. Its top edge catches the light and
  /// it casts a shadow below; a press sinks it.
  raised,
}

/// How a surface looks at one moment: what [StudioSurface] paints and what
/// [AnimatedStudioSurface] moves between.
@immutable
class StudioDecoration with Diagnosticable {
  /// A surface of [fill] falling to [fillLow], at [depth].
  const StudioDecoration({
    required this.fill,
    required this.fillLow,
    required this.depth,
    this.foreground,
    this.radius = 6,
    this.corners,
    this.borderRadius,
    this.travel = 0,
    this.glow = const Color(0x00000000),
    this.edge = const Color(0x00000000),
    this.focus = const Color(0x00000000),
    this.brushed = false,
    this.presence = 1,
    this.shape,
    this.iconColor,
    this.relief,
    this.shadows,
    this.recessGlow = const Color(0x00000000),
  });

  /// The surface's colour at its top, where the light falls.
  final Color fill;

  /// Its colour at its foot.
  final Color fillLow;

  /// Where it stands.
  final StudioDepth depth;

  /// The text and glyphs on it; null leaves them as they are.
  final Color? foreground;

  /// Its corners, 6 by default (a key's, [StudioThemeData.radiusKey]). A
  /// surface set in another is concentric with it: its radius is the outer one
  /// less the inset.
  final double radius;

  /// The step each corner takes when a part's style names its own
  /// (`RawStyle.corners`), drawn
  /// at the theme's [StudioThemeData.shapeScheme] where the surface is drawn
  /// ([resolveCorners]); a corner left null keeps [radius]. Null: every
  /// corner [radius].
  final RawCorners? corners;

  /// Each corner's own radius: what a part's style's
  /// `shape` gives (as Material's `ButtonStyle.shape` takes any border),
  /// or what [corners] resolve to. It wins over [corners] and [radius]; a
  /// radius past half the surface's shorter side stands at that half, so a
  /// corner of `double.infinity` is a full round end.
  final BorderRadiusGeometry? borderRadius;

  /// An outline radii alone don't say: a part's style's `shape` when it is not a rounded rectangle (a bevel, a notch,
  /// a star, a [RawCornerBorder] of another style). The surface, its relief, its edge light and its focus light follow
  /// its path. It wins over [borderRadius], [corners] and [radius]. Null: the corners those give.
  final ShapeBorder? shape;

  /// How far a raised surface has sunk under a press: 0 at rest, 1 home.
  final double travel;

  /// The light a lit surface gives off round it; transparent for none.
  final Color glow;

  /// A line inside the surface's edge: a style's own side, a latched key's
  /// lit rim. Studio's states draw none; they are light ([focus],
  /// [recessGlow]).
  final Color edge;

  /// Light glowing from inside a recess, round its walls: a field in error
  /// (the danger light), a pane held or pointed at. Transparent for none.
  final Color recessGlow;

  /// The keyboard's light. Round a raised or level surface it spills softly
  /// from the gap between the surface and what it stands in; a recess glows
  /// from inside; a surface with no body ([presence] 0) is lit from behind.
  /// No line is drawn. A transparent color leaves the light off.
  final Color focus;

  /// Whether the metal shows its brush ([StudioThemeData.textureStrength]).
  final bool brushed;

  /// How much of the surface is there: 1 whole, 0 gone but for its focus light.
  /// A recess that only shows under a press (a key with no cap) fades in by
  /// it.
  final double presence;

  /// The glyphs' colour on it; null: [foreground]'s.
  final Color? iconColor;

  /// The relief as a multiple of the look's (a style's `depth`): how far a raised surface stands and travels and how deep
  /// a recess reaches; 0 is flat. Null: the theme's ([StudioLight.depth]).
  final double? relief;

  /// Shadows as given (a style's `shadows`), drawn under the surface along its outline in place of the cast shadow a
  /// raised or level surface throws; a recess keeps its walls. Null: the surface's own.
  final List<BoxShadow>? shadows;

  /// A copy with the given fields replaced.
  StudioDecoration copyWith({
    Color? fill,
    Color? fillLow,
    StudioDepth? depth,
    Color? foreground,
    double? radius,
    RawCorners? corners,
    BorderRadiusGeometry? borderRadius,
    double? travel,
    Color? glow,
    Color? edge,
    Color? focus,
    bool? brushed,
    double? presence,
    ShapeBorder? shape,
    Color? iconColor,
    double? relief,
    List<BoxShadow>? shadows,
    Color? recessGlow,
  }) => StudioDecoration(
    fill: fill ?? this.fill,
    fillLow: fillLow ?? this.fillLow,
    depth: depth ?? this.depth,
    foreground: foreground ?? this.foreground,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    borderRadius: borderRadius ?? this.borderRadius,
    travel: travel ?? this.travel,
    glow: glow ?? this.glow,
    edge: edge ?? this.edge,
    focus: focus ?? this.focus,
    brushed: brushed ?? this.brushed,
    presence: presence ?? this.presence,
    shape: shape ?? this.shape,
    iconColor: iconColor ?? this.iconColor,
    relief: relief ?? this.relief,
    shadows: shadows ?? this.shadows,
    recessGlow: recessGlow ?? this.recessGlow,
  );

  // Its corners as radii, for a lerp that moves them one by one.
  BorderRadiusGeometry get _radii =>
      borderRadius ?? BorderRadius.all(Radius.circular(radius));

  /// This surface with its [corners] drawn at [theme]'s: each step set at [StudioThemeData.shapeScheme]'s radius, as [borderRadius]. A surface
  /// with no [corners], or one whose [borderRadius] is given, is itself.
  /// [StudioSurface] calls it, so a part only names the steps.
  StudioDecoration resolveCorners(StudioThemeData theme) {
    final asked = corners;
    if (asked == null) return this;
    if (borderRadius != null) return _withCorners(null, borderRadius);
    final held = asked;
    final scale = theme.shapeScheme.corners;
    Radius at(RawCorner? step) => Radius.circular(switch (step) {
      null => radius,
      RawCorner.none => 0,
      RawCorner.extraSmall => scale.extraSmall,
      RawCorner.small => scale.small,
      RawCorner.medium => scale.medium,
      RawCorner.large => scale.large,
      RawCorner.extraLarge => scale.extraLarge,
      RawCorner.full => double.infinity,
    });
    return _withCorners(
      null,
      BorderRadiusDirectional.only(
        topStart: at(held.topStart),
        topEnd: at(held.topEnd),
        bottomStart: at(held.bottomStart),
        bottomEnd: at(held.bottomEnd),
      ),
    );
  }

  StudioDecoration _withCorners(
    RawCorners? corners,
    BorderRadiusGeometry? radii,
  ) => StudioDecoration(
    fill: fill,
    fillLow: fillLow,
    depth: depth,
    foreground: foreground,
    radius: radius,
    corners: corners,
    borderRadius: radii,
    travel: travel,
    glow: glow,
    edge: edge,
    focus: focus,
    brushed: brushed,
    presence: presence,
    shape: shape,
    iconColor: iconColor,
    relief: relief,
    shadows: shadows,
    recessGlow: recessGlow,
  );

  /// Between [a] and [b] at [t].
  static StudioDecoration lerp(
    StudioDecoration a,
    StudioDecoration b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return StudioDecoration(
      fill: c(a.fill, b.fill),
      fillLow: c(a.fillLow, b.fillLow),
      depth: t < 0.5 ? a.depth : b.depth,
      foreground: a.foreground == null || b.foreground == null
          ? (t < 0.5 ? a.foreground : b.foreground)
          : c(a.foreground!, b.foreground!),
      radius: a.radius + (b.radius - a.radius) * t,
      corners: t < 0.5 ? a.corners : b.corners,
      borderRadius: a.borderRadius == null && b.borderRadius == null
          ? null
          : BorderRadiusGeometry.lerp(a._radii, b._radii, t),
      travel: a.travel + (b.travel - a.travel) * t,
      glow: c(a.glow, b.glow),
      edge: c(a.edge, b.edge),
      focus: c(a.focus, b.focus),
      brushed: t < 0.5 ? a.brushed : b.brushed,
      presence: a.presence + (b.presence - a.presence) * t,
      shape: a.shape != null && b.shape != null
          ? ShapeBorder.lerp(a.shape, b.shape, t)
          : (t < 0.5 ? a.shape : b.shape),
      iconColor: a.iconColor == null || b.iconColor == null
          ? (t < 0.5 ? a.iconColor : b.iconColor)
          : c(a.iconColor!, b.iconColor!),
      relief: a.relief == null && b.relief == null
          ? null
          : ui.lerpDouble(a.relief ?? 1, b.relief ?? 1, t),
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
      recessGlow: c(a.recessGlow, b.recessGlow),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioDecoration &&
      other.fill == fill &&
      other.fillLow == fillLow &&
      other.depth == depth &&
      other.foreground == foreground &&
      other.radius == radius &&
      other.corners == corners &&
      other.borderRadius == borderRadius &&
      other.travel == travel &&
      other.glow == glow &&
      other.edge == edge &&
      other.focus == focus &&
      other.brushed == brushed &&
      other.presence == presence &&
      other.shape == shape &&
      other.iconColor == iconColor &&
      other.relief == relief &&
      other.recessGlow == recessGlow &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    fillLow,
    depth,
    foreground,
    radius,
    corners,
    borderRadius,
    travel,
    glow,
    edge,
    focus,
    brushed,
    presence,
    shape,
    iconColor,
    relief,
    recessGlow,
    shadows == null ? null : Object.hashAll(shadows!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('fillLow', fillLow))
      ..add(EnumProperty<StudioDepth>('depth', depth))
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<RawCorners>('corners', corners, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('travel', travel))
      ..add(ColorProperty('glow', glow))
      ..add(ColorProperty('focus', focus))
      ..add(
        DiagnosticsProperty<ShapeBorder>('shape', shape, defaultValue: null),
      )
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(DoubleProperty('relief', relief, defaultValue: null))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }
}

/// The light and shadow a surface is painted with, from the theme: how dark a
/// shadow falls and how bright an edge catches the light in this theme.
@immutable
class StudioLight {
  /// The light [colors] sets, the brush at [brush] (1 the look's), every corner cut in [cornerStyle], the lines
  /// [stroke] wide and the relief at [depth] (1 the look's).
  const StudioLight({
    required this.colors,
    required this.brush,
    required this.highContrast,
    this.cornerStyle = RawCornerStyle.round,
    this.stroke = 1,
    this.depth = 1,
    this.material = StudioPanelMaterial.brushed,
    this.keyForm = StudioKeyForm.cap,
  });

  /// The room's light at [context]: the theme's, with the brush gone and the
  /// edges drawn in high contrast.
  factory StudioLight.of(BuildContext context) {
    final theme = StudioTheme.of(context);
    final high = MediaQuery.maybeHighContrastOf(context) ?? false;
    // By night the grain catches less light: on dark metal the same brush
    // would read as coarse static over a wide panel.
    final room = theme.colors.brightness == Brightness.dark ? 0.6 : 0.8;
    final shape = theme.shapeScheme;
    return StudioLight(
      colors: theme.colors,
      brush: high ? 0 : theme.textureStrength * room,
      highContrast: high,
      cornerStyle: shape.corners.style,
      stroke: shape.stroke ?? 1,
      depth: shape.depth ?? 1,
      material: theme.panel,
      keyForm: theme.key,
    );
  }

  /// The theme's colours.
  final StudioColors colors;

  /// How strongly the metal's brush shows.
  final double brush;

  /// Whether every surface also takes an outline, for high contrast.
  final bool highContrast;

  /// How every surface's corners are cut, from the theme's [RawShapeScheme]: a milled arc ([RawCornerStyle.round]) by
  /// default; a bevel, a notch, a step or a scoop are drawn as given, the relief and the light following the outline.
  final RawCornerStyle cornerStyle;

  /// The width of the lines a surface is drawn with (its lit edge, a recess's wall, a lit edge, the high-contrast
  /// outline): 1 by default, the theme's [RawShapeScheme.stroke] when it gives one.
  final double stroke;

  /// The relief as a multiple of the look's: how far a key stands and travels, how far its shadow falls and how deep
  /// a recess's inner shadow reaches. 1 by default; 0 is flat; the theme's [RawShapeScheme.depth] when it gives one.
  final double depth;

  /// What the panels are made of: their grain and how their edges catch the light.
  final StudioPanelMaterial material;

  /// The keys' form: how far they travel and stand, their finish and skirt.
  final StudioKeyForm keyForm;

  // This light with the relief at [depth].
  StudioLight _withDepth(double depth) => StudioLight(
    colors: colors,
    brush: brush,
    highContrast: highContrast,
    cornerStyle: cornerStyle,
    stroke: stroke,
    depth: depth,
    material: material,
    keyForm: keyForm,
  );

  // This light at [face]'s own relief, where its style gives one.
  StudioLight _for(StudioDecoration face) =>
      face.relief == null ? this : _withDepth(depth * face.relief!);

  bool get _night => colors.brightness == Brightness.dark;

  /// How dark a cast shadow is.
  double get castStrength => _night ? 0.62 : 0.26;

  /// How dark the shadow inside a recess is.
  double get innerStrength => _night ? 0.85 : 0.52;

  // Dark glass by night: how much of the edge light it reflects high up,
  // and how much the wall inside its lower lip catches.
  double get _sheen => _night ? 0.8 : 0;
  double get _lowerWall => _night ? 1.6 : 0;

  // How much of the edge light a recess's lower lip catches: by night the
  // edge light is faint, so the lip takes more of it.
  double get _lowerLip => _night ? 3.4 : 0.9;

  @override
  bool operator ==(Object other) =>
      other is StudioLight &&
      other.colors == colors &&
      other.brush == brush &&
      other.highContrast == highContrast &&
      other.cornerStyle == cornerStyle &&
      other.stroke == stroke &&
      other.depth == depth &&
      other.material == material &&
      other.keyForm == keyForm;

  @override
  int get hashCode => Object.hash(
    colors,
    brush,
    highContrast,
    cornerStyle,
    stroke,
    depth,
    material,
    keyForm,
  );
}

/// Paints [decoration] round [child]: the cast shadow or the recess, the surface lit
/// from the top (sunk by its [StudioDecoration.travel]), its glow, its lit edge and
/// its focus light round its edge.
///
/// The surface's size is its surface's: shadows, glows and the focus light fall
/// outside it, so a raised surface lines up with a sunk one beside it. Leave 6 px
/// of space round a raised or lit surface where a clip could cut it.
///
/// It is the primitive every Studio part is drawn with, public so an app's own
/// part can wear the look.
///
/// ```dart
/// StudioSurface(decoration: StudioDecoration(fill: colors.key, fillLow: colors.keyLow, depth: StudioDepth.raised), child: const Text('Key'))
/// ```
class StudioSurface extends StatelessWidget {
  /// [child] on [decoration].
  const StudioSurface({super.key, required this.decoration, this.child})
    : _inBank = false,
      _seat = false;

  const StudioSurface._(
    this._inBank,
    this._seat, {
    required this.decoration,
    this.child,
  });

  final bool _inBank;

  // Whether the key sits in a socket milled into the plate it is on.
  final bool _seat;

  /// How it looks.
  final StudioDecoration decoration;

  /// What stands on the surface.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final face = decoration.resolveCorners(StudioTheme.of(context));
    final light = StudioLight.of(context)._for(face);
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final sink = face.depth == StudioDepth.raised
        ? face.travel *
              StudioMetrics.pressTravel *
              light.depth *
              light.keyForm.travel
        : 0.0;
    Widget? content = child;
    if (content != null &&
        (face.foreground != null || face.iconColor != null)) {
      content = IconTheme.merge(
        data: IconThemeData(color: face.iconColor ?? face.foreground),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: face.foreground),
          child: content,
        ),
      );
    }
    return CustomPaint(
      painter: StudioDecorationPainter._(
        _inBank,
        _seat,
        decoration: face,
        light: light,
        ratio: ratio,
        textDirection: Directionality.maybeOf(context),
      ),
      child: content == null
          ? null
          : Transform.translate(offset: Offset(0, sink), child: content),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<StudioDecoration>('decoration', decoration),
    );
  }
}

/// Paints a [StudioDecoration] in [light] over a box: what [StudioSurface] draws,
/// public for a part that paints its own surface round other paint.
class StudioDecorationPainter extends CustomPainter {
  /// [decoration] in [light], its brush at [ratio] device pixels a logical one.
  StudioDecorationPainter({
    required this.decoration,
    required this.light,
    this.ratio = 1,
    this.textDirection,
  }) : _inBank = false,
       _seat = false;

  StudioDecorationPainter._(
    this._inBank,
    this._seat, {
    required this.decoration,
    required this.light,
    required this.ratio,
    this.textDirection,
  });

  final bool _inBank;
  final bool _seat;

  /// The surface.
  final StudioDecoration decoration;

  /// The room's light.
  final StudioLight light;

  /// Device pixels per logical pixel, for the brush.
  final double ratio;

  /// Which way the surface's own corners ([StudioDecoration.borderRadius]) read: a
  /// start corner is the left one in left-to-right text. Null reads them
  /// left to right.
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) => _paintFace(
    canvas,
    Offset.zero & size,
    decoration,
    light,
    ratio,
    _inBank,
    textDirection,
    _seat,
  );

  @override
  bool shouldRepaint(StudioDecorationPainter old) =>
      old.decoration != decoration ||
      old.light != light ||
      old.ratio != ratio ||
      old.textDirection != textDirection ||
      old._inBank != _inBank ||
      old._seat != _seat;
}

/// Paints [decoration] in [light] over [rect] on [canvas]: what every Studio
/// surface is.
void paintStudioDecoration(
  Canvas canvas,
  Rect rect,
  StudioDecoration decoration,
  StudioLight light, {
  double ratio = 1,
  TextDirection? textDirection,
}) => _paintFace(canvas, rect, decoration, light, ratio, false, textDirection);

/// The keyboard's light in [c]: the lamp's own colour, the brighter of the
/// theme's focus colour and its indicator. It is a light in light mode as in
/// dark, never darkened to stand out on pale metal.
Color studioFocusLight(StudioColors c) =>
    c.focusRing.computeLuminance() >= c.indicator.computeLuminance()
    ? c.focusRing
    : c.indicator;

/// What a part stands on ([StudioGroundScope]).
enum StudioGround {
  /// The chassis: the page itself. The default.
  chassis,

  /// A plate of brushed metal set in the chassis or laid over it: a panel,
  /// a dialog, a sheet.
  plate,

  /// A pane of glass set into the metal: a display. Keys stand on its floor.
  glass,
}

/// Says what the parts under it stand on. A key on a plate sits in a socket
/// milled into it, as a bank's keys do; on the chassis it stands as it is.
/// [StudioPanel] and Studio's dialogs and sheets set it; an app that draws a
/// plate of its own wraps its content in one. With none above a part, the
/// part is on the chassis.
///
/// ```dart
/// StudioGroundScope(ground: StudioGround.plate, child: StudioButton(const Text('Mark'), onPressed: mark))
/// ```
class StudioGroundScope extends InheritedWidget {
  /// Puts [child] on [ground].
  const StudioGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What the parts below stand on.
  final StudioGround ground;

  /// The ground [context] stands on: [StudioGround.chassis] with no scope
  /// above.
  static StudioGround of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioGroundScope>()?.ground ??
      StudioGround.chassis;

  @override
  bool updateShouldNotify(StudioGroundScope oldWidget) =>
      oldWidget.ground != ground;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<StudioGround>('ground', ground));
  }
}

// A face's outline: an [RRect] for round corners (Flutter's fast path, the look's own), else any [ShapeBorder]'s path
// over a box. Moved, grown or shrunk as the painter needs; a shape's grown outline is its path over the grown box.
@immutable
class _Outline {
  const _Outline.rrect(RRect this.rrect)
    : shape = null,
      box = null,
      direction = null;

  const _Outline.shape(ShapeBorder this.shape, Rect this.box, this.direction)
    : rrect = null;

  final RRect? rrect;
  final ShapeBorder? shape;
  final Rect? box;
  final TextDirection? direction;

  Rect get outerRect => rrect?.outerRect ?? box!;

  double get height => outerRect.height;

  _Outline shift(Offset by) => rrect != null
      ? _Outline.rrect(rrect!.shift(by))
      : _Outline.shape(shape!, box!.shift(by), direction);

  _Outline inflate(double by) => rrect != null
      ? _Outline.rrect(rrect!.inflate(by))
      : _Outline.shape(shape!, box!.inflate(by), direction);

  _Outline deflate(double by) => inflate(-by);

  Path get path => rrect != null
      ? (Path()..addRRect(rrect!))
      : shape!.getOuterPath(box!, textDirection: direction);

  void draw(Canvas canvas, Paint paint) => rrect != null
      ? canvas.drawRRect(rrect!, paint)
      : canvas.drawPath(path, paint);

  void clip(Canvas canvas) =>
      rrect != null ? canvas.clipRRect(rrect!) : canvas.clipPath(path);

  // Whether every corner is a full round end (a circle or a stadium): what is
  // set into the face (a mechanical cap's dish) follows the round.
  bool get fullRound {
    final half = outerRect.shortestSide / 2 - 0.01;
    bool full(Radius c) => c.x >= half && c.y >= half;
    final rr = rrect;
    if (rr != null) {
      return full(rr.tlRadius) &&
          full(rr.trRadius) &&
          full(rr.blRadius) &&
          full(rr.brRadius);
    }
    final s = shape;
    if (s is CircleBorder || s is StadiumBorder) return true;
    if (s is RawCornerBorder) {
      final r = s.borderRadius.resolve(direction ?? TextDirection.ltr);
      return full(r.topLeft) &&
          full(r.topRight) &&
          full(r.bottomLeft) &&
          full(r.bottomRight);
    }
    return false;
  }

  // The box the round stands in: a circle's square, else the outline's box.
  Rect get roundBox => shape is CircleBorder
      ? Rect.fromCenter(
          center: outerRect.center,
          width: outerRect.shortestSide,
          height: outerRect.shortestSide,
        )
      : outerRect;
}

// The face's outline over [rect]: its [StudioDecoration.shape] when given; else its own corners ([StudioDecoration.borderRadius])
// or [StudioDecoration.radius] all round, each at most half the shorter side, cut in [style].
_Outline _outline(
  Rect rect,
  StudioDecoration face,
  TextDirection? direction,
  RawCornerStyle style,
) {
  final shape = face.shape;
  if (shape != null) return _Outline.shape(shape, rect, direction);
  final radii = face.borderRadius;
  final RRect rounded;
  if (radii == null) {
    rounded = RRect.fromRectAndRadius(rect, Radius.circular(face.radius));
  } else {
    final r = radii.resolve(direction ?? TextDirection.ltr);
    final most = rect.shortestSide / 2;
    // A full round end (an infinite radius) eased toward a finite one stands at the half until it arrives.
    double hold(double r) => r.isNaN ? most : math.min(r, most);
    Radius held(Radius c) => Radius.elliptical(hold(c.x), hold(c.y));
    rounded = RRect.fromRectAndCorners(
      rect,
      topLeft: held(r.topLeft),
      topRight: held(r.topRight),
      bottomLeft: held(r.bottomLeft),
      bottomRight: held(r.bottomRight),
    );
  }
  if (style == RawCornerStyle.round) return _Outline.rrect(rounded);
  return _Outline.shape(
    RawCornerBorder(
      style: style,
      borderRadius: BorderRadius.only(
        topLeft: rounded.tlRadius,
        topRight: rounded.trRadius,
        bottomLeft: rounded.blRadius,
        bottomRight: rounded.brRadius,
      ),
    ),
    rect,
    TextDirection.ltr,
  );
}

// How far a key's socket stands off the key.
const double _socketGap = 2;

void _paintFace(
  Canvas canvas,
  Rect rect,
  StudioDecoration face,
  StudioLight light,
  double ratio,
  bool inBank, [
  TextDirection? direction,
  bool seat = false,
]) {
  light = light._for(face);
  final sink = face.depth == StudioDepth.raised
      ? face.travel *
            StudioMetrics.pressTravel *
            light.depth *
            light.keyForm.travel
      : 0.0;
  final rest = _outline(rect, face, direction, light.cornerStyle);
  // A key mounted in a bank travels into its socket. Its outline stays on
  // the socket's keylines while its legend, edge light and shadow move.
  final body = inBank ? rest : rest.shift(Offset(0, sink));
  final whole = face.presence > 0;
  final recess = face.depth == StudioDepth.sunk;
  // A key on a plate sits in a socket milled into it, as a bank's keys do.
  if (seat && whole && !recess) _paintSocket(canvas, rest, light);
  // The keyboard's light spills from the gap round a key or a recess, under
  // it: on what the part stands in, so it shows whatever the part's own
  // state (a fault's glow stays inside the recess).
  if (whole && face.focus.a > 0) {
    _gapLight(
      canvas,
      rest,
      _focusColor(face.focus, light),
      _seamLight(face.focus, light),
      socket: seat && !recess,
    );
  }
  final layered = face.presence < 1;
  if (whole) {
    if (layered) {
      canvas.saveLayer(
        rect.inflate(8),
        Paint()..color = Color.fromRGBO(0, 0, 0, face.presence),
      );
    }
    _paintBody(canvas, rect, body, rest, face, light, ratio, sink);
    if (layered) canvas.restore();
  } else {
    // A capless key's lit rim, with no cap round it.
    _paintRim(canvas, body, face.edge, light.stroke);
    // With no body of its own, the keyboard's light is behind its legend.
    if (face.focus.a > 0) {
      _backLight(canvas, body, _seamLight(face.focus, light));
    }
  }
  if (recess && whole) {
    // A recess glows from inside: its own light (a fault's), then the
    // keyboard's.
    if (face.recessGlow.a > 0) {
      _recessLight(canvas, body, face.recessGlow, reach: 11);
    }
    if (face.focus.a > 0) {
      _recessLight(
        canvas,
        body,
        _focusColor(face.focus, light),
        reach: 6,
        foot: true,
      );
    }
  }
}

// The keyboard's light where it meets the metal: the lamp's own colour at
// [focus]'s strength, by day as by night.
Color _seamLight(Color focus, StudioLight light) =>
    studioFocusLight(light.colors).withValues(alpha: focus.a);

// The keyboard's light in [light]'s indicator, at [focus]'s strength.
Color _focusColor(Color focus, StudioLight light) =>
    studioFocusLight(light.colors).withValues(alpha: focus.a);

// A socket milled into a plate for the key at [rest]: its floor in shadow
// under the top lip, its lower lip catching the light.
void _paintSocket(Canvas canvas, _Outline rest, StudioLight light) {
  final cut = rest.inflate(_socketGap);
  final edge = light.colors.edgeLight;
  final d = math.max(light.depth, 0.5);
  cut
      .shift(Offset(0, d))
      .draw(
        canvas,
        Paint()
          ..color = edge.withValues(
            alpha: math.min(1, edge.a * light._lowerLip),
          ),
      );
  // The floor is the plate's own metal in the shade of the cut, darkest
  // under the top lip.
  final floor = Color.lerp(light.colors.panelLow, light.colors.slot, 0.5)!;
  cut.draw(
    canvas,
    Paint()
      ..shader = ui.Gradient.linear(
        cut.outerRect.topCenter,
        cut.outerRect.bottomCenter,
        [Color.lerp(floor, light.colors.slot, 0.5)!, floor],
      ),
  );
}

// Light spilling from the gap round a key: the seam itself lit in [seam]
// (the theme's focus colour, which reads on the metal by day and by night),
// and [color] falling off softly on what the key stands in. Drawn under the
// key.
void _gapLight(
  Canvas canvas,
  _Outline rest,
  Color color,
  Color seam, {
  bool socket = false,
}) {
  if (socket) {
    // In a socket the light fills the cut and comes up over its lower lip
    // onto the plate.
    // Faint along the top lip and the sides' upper run, full along the
    // foot: light from under the key's front, not a line round it.
    final cut = rest.outerRect.inflate(_socketGap + 1.4);
    const stops = [0.0, 0.55, 1.0];
    final lip = rest.shift(const Offset(0, 7.5)).inflate(_socketGap - 0.6);
    lip.draw(
      canvas,
      Paint()
        ..shader = ui.Gradient.linear(
          cut.topCenter,
          lip.outerRect.bottomCenter,
          [
            seam.withValues(alpha: 0),
            seam.withValues(alpha: seam.a * 0.25),
            seam,
          ],
          stops,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
    );
    rest
        .inflate(_socketGap + 1.4)
        .draw(
          canvas,
          Paint()
            ..shader = ui.Gradient.linear(cut.topCenter, cut.bottomCenter, [
              seam.withValues(alpha: 0),
              seam.withValues(alpha: seam.a * 0.1),
              seam.withValues(alpha: seam.a * 0.9),
            ], stops)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
        );
    rest
        .inflate(_socketGap)
        .draw(
          canvas,
          Paint()
            ..shader = ui.Gradient.linear(cut.topCenter, cut.bottomCenter, [
              color.withValues(alpha: 0),
              color.withValues(alpha: color.a * 0.12),
              color,
            ], stops),
        );
    return;
  }
  rest
      .inflate(2.5)
      .draw(
        canvas,
        Paint()
          ..color = color.withValues(alpha: color.a * 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
      );
  // The seam itself: faint along the top, where the part hides it, and
  // full along the foot, so the light never closes into a line round the
  // part.
  final box = rest.outerRect.inflate(2.3);
  rest
      .inflate(2.3)
      .draw(
        canvas,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            [
              seam.withValues(alpha: seam.a * 0.08),
              seam.withValues(alpha: seam.a * 0.3),
              seam.withValues(alpha: seam.a * 0.95),
            ],
            const [0, 0.55, 1],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
      );
  // The most along the foot, where the part stands off what it is set in.
  rest
      .shift(const Offset(0, 5.2))
      .inflate(1.6)
      .draw(
        canvas,
        Paint()
          ..color = seam
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
}

// Light from inside a recess: brightest against its walls, falling off
// toward the middle of its floor. With [foot] it is the keyboard's light.
void _recessLight(
  Canvas canvas,
  _Outline body,
  Color color, {
  required double reach,
  bool foot = false,
}) {
  final box = body.outerRect;
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = reach
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, reach * 0.55);
  if (foot) {
    // The keyboard's light comes up along the recess's foot and is faint
    // against its upper walls: light, not a frame inside the recess.
    paint.shader = ui.Gradient.linear(
      box.topCenter,
      box.bottomCenter,
      [
        color.withValues(alpha: color.a * 0.1),
        color.withValues(alpha: color.a * 0.3),
        color.withValues(alpha: color.a * 0.9),
      ],
      const [0, 0.55, 1],
    );
  } else {
    paint.color = color.withValues(alpha: color.a * 0.85);
  }
  canvas.save();
  body.clip(canvas);
  body.draw(canvas, paint);
  canvas.restore();
}

// Light behind a legend that has no key of its own: inside the part's box,
// with no edge, a little all over and the most along its foot, where it
// comes up from under the legend.
void _backLight(Canvas canvas, _Outline body, Color color) {
  final box = body.outerRect;
  // A wide part (a row) needs less of it than a word or a line of words.
  final reach = box.width > 200 ? 8.0 : math.min(13.5, box.height * 0.5);
  final foot = Rect.fromLTRB(
    box.left,
    box.bottom - reach,
    box.right,
    box.bottom,
  );
  canvas.save();
  body.clip(canvas);
  // The light comes up from the foot and thins toward the top: no flat
  // slab of it.
  canvas.drawRect(
    box,
    Paint()
      ..shader = ui.Gradient.linear(box.topCenter, box.bottomCenter, [
        color.withValues(alpha: color.a * 0.08),
        color.withValues(alpha: color.a * 0.3),
      ]),
  );
  canvas.drawRect(
    foot,
    Paint()
      ..shader = ui.Gradient.linear(
        foot.topCenter,
        foot.bottomCenter,
        [
          color.withValues(alpha: 0),
          color.withValues(alpha: color.a * 0.8),
          color,
        ],
        const [0, 0.55, 1],
      ),
  );
  canvas.restore();
}

/// The keyboard's light round [outline], with no line: it spills softly from
/// the gap round a surface, or with [inside] glows within a recess. The
/// surface is painted over it. It follows [focus]'s opacity.
void paintStudioFocusLight(
  Canvas canvas,
  RRect outline,
  Color focus,
  StudioLight light, {
  bool inside = false,
}) {
  if (focus.a == 0) return;
  final lit = _focusColor(focus, light);
  final shape = _Outline.rrect(outline);
  if (inside) {
    _recessLight(canvas, shape, lit, reach: 6, foot: true);
  } else {
    _gapLight(canvas, shape, lit, _seamLight(focus, light));
  }
}

// The height from which a recess is a window (a field's glass, a bank of
// keys, a pane), not a slot: by night its lips show.
const double _windowFrom = 28;

// How far down dark glass reflects the room by night.
const double _reflectionReach = 24;

void _paintBody(
  Canvas canvas,
  Rect rect,
  _Outline body,
  _Outline rest,
  StudioDecoration face,
  StudioLight light,
  double ratio,
  double sink,
) {
  final shadow = light.colors.shadow;
  final edge = light.colors.edgeLight;
  // The relief's reach and the lines' width, the look's at 1.
  final d = light.depth;
  final s = light.stroke;

  if (face.glow.a > 0) {
    body
        .inflate(1)
        .draw(
          canvas,
          Paint()
            ..color = face.glow
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
  }

  // A style's own shadows, as given, in place of the cast shadow.
  final given = face.shadows;
  if (given != null) {
    for (final s in given) {
      rest.inflate(s.spreadRadius).shift(s.offset).draw(canvas, s.toPaint());
    }
  }

  switch (face.depth) {
    case StudioDepth.raised:
      final lift = 1 - face.travel;
      final key = light.keyForm;
      // How far the key stands: the relief at the key form's height.
      final h = d * key.height;
      // The contact line, always: the key stands on the metal.
      if (given == null && h > 0) {
        rest
            .shift(Offset(0, h))
            .draw(
              canvas,
              Paint()
                ..color = shadow.withValues(alpha: light.castStrength * 1.1),
            );
      }
      if (given == null && lift > 0 && h > 0) {
        rest
            .shift(Offset(0, (1 + 1.5 * lift) * h))
            .draw(
              canvas,
              Paint()
                ..color = shadow.withValues(
                  alpha: light.castStrength * 0.8 * lift,
                )
                ..maskFilter = MaskFilter.blur(
                  BlurStyle.normal,
                  (0.5 + 2.5 * lift) * h,
                ),
            );
      }
      var top = Color.lerp(face.fill, face.fillLow, 0.55 * face.travel)!;
      var low = Color.lerp(face.fillLow, shadow, 0.06 * face.travel)!;
      if (key.matte) {
        // A matte face: one even tone, no gloss running down it.
        top = low = Color.lerp(top, low, 0.5)!;
      }
      _fill(canvas, body, top, low);
      if (face.brushed) _brush(canvas, body, light, ratio);
      if (key.skirt > 0) {
        _skirt(canvas, body, key.skirt, shadow, edge, light, top, low);
      }
      if (key.dome > 0) _dome(canvas, body, key.dome, edge, shadow, light, top);
      if (key.printed) _printedFrame(canvas, body, shadow, light, s);
      // The top edge catches the light; pressed home it is in shadow. A
      // brushed graphite cap (the lit key) catches more of it, and by night
      // every cap does, so its edge still parts it from the dark metal it
      // stands on (a checkbox's key 3:1 from the chassis).
      final catchLight = face.brushed || light._night ? 2.5 : 1.0;
      _edgeLine(
        canvas,
        body,
        edge.withValues(
          alpha: (edge.a * lift * catchLight * key.sheen).clamp(0.0, 1.0),
        ),
        top: true,
        width: s,
      );
      _edgeLine(
        canvas,
        body,
        shadow.withValues(alpha: light.castStrength * 0.5),
        top: false,
        width: s,
      );
      if (face.travel > 0 && d > 0) {
        _innerShadow(
          canvas,
          body,
          shadow.withValues(alpha: light.innerStrength * 0.45 * face.travel),
          drop: 1.5 * d,
          blur: 2 * d,
        );
      }
    case StudioDepth.level:
      // A clear face casts nothing: its shadow would show through it.
      if (given == null && face.fill.a > 0 && d > 0) {
        rest
            .shift(Offset(0, d))
            .draw(
              canvas,
              Paint()
                ..color = shadow.withValues(alpha: light.castStrength * 0.9),
            );
        rest
            .shift(Offset(0, 2 * d))
            .draw(
              canvas,
              Paint()
                ..color = shadow.withValues(alpha: light.castStrength * 0.45)
                ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * d),
            );
      }
      _fill(canvas, body, face.fill, face.fillLow);
      if (face.brushed) _brush(canvas, body, light, ratio);
      final sheen = face.brushed ? light.material.sheen : 1.0;
      _edgeLine(
        canvas,
        body,
        sheen == 1
            ? edge
            : edge.withValues(alpha: (edge.a * sheen).clamp(0.0, 1.0)),
        top: true,
        width: s,
      );
    case StudioDepth.sunk:
      // The lower lip catches the light below the recess: by night as
      // strongly as the day's bevel, so a well stands 3:1 from the dark
      // metal round it.
      if (d > 0) {
        rest
            .shift(Offset(0, d))
            .draw(
              canvas,
              Paint()
                ..color = edge.withValues(
                  alpha: math.min(1, edge.a * light._lowerLip),
                ),
            );
      }
      // A recess is shaded under its top lip and catches the light low
      // down: its fill runs from its low tone at the top to its own below,
      // the other way to a raised face.
      _fill(canvas, body, face.fillLow, face.fill);
      if (face.brushed) _brush(canvas, body, light, ratio);
      // A pane (glass a page reads on) sits deeper than a slot: its lip
      // casts a longer shadow.
      final pane = body.height > StudioMetrics.paneDepthFrom;
      // A window (a field's glass, a bank of keys, a pane), not a slot.
      final window = body.height >= _windowFrom;
      // Dark glass by night: a shadow can't darken it, so the light shows
      // the recess. The glass reflects the room in a strip under the shadow
      // its top lip casts, clear of the first row a pane holds, and the wall
      // inside its lower lip faces the light.
      if (window && light._sheen > 0) {
        final reach = math.min(body.height * 0.6, _reflectionReach);
        body.draw(
          canvas,
          Paint()
            ..shader = ui.Gradient.linear(
              body.outerRect.topCenter,
              body.outerRect.topCenter + Offset(0, reach),
              [
                edge.withValues(alpha: edge.a * light._sheen),
                edge.withValues(alpha: 0),
              ],
            ),
        );
      }
      if (d > 0) {
        _innerShadow(
          canvas,
          body,
          shadow.withValues(alpha: light.innerStrength * (pane ? 0.85 : 0.7)),
          drop: (pane ? 3 : 2) * d,
          blur: (pane ? 6 : 3) * d,
        );
      }
      // The recess's wall: dark under the top lip, gone by the bottom one
      // (which catches the light), never an outline all round.
      body
          .deflate(s / 2)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s
              ..shader = ui.Gradient.linear(
                body.outerRect.topCenter,
                body.outerRect.bottomCenter,
                [
                  shadow.withValues(alpha: light.innerStrength * 0.7),
                  shadow.withValues(alpha: light.innerStrength * 0.12),
                ],
              ),
          );
      if (window && light._lowerWall > 0) {
        _edgeLine(
          canvas,
          body,
          edge.withValues(alpha: math.min(1, edge.a * light._lowerWall)),
          top: false,
          width: s,
        );
      }
  }

  if (light.highContrast) {
    body
        .deflate(s / 2)
        .draw(
          canvas,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s
            ..color = light.colors.legend,
        );
  }
  _paintRim(canvas, body, face.edge, s);
}

void _paintRim(Canvas canvas, _Outline body, Color rim, double stroke) {
  if (rim.a <= 0) return;
  body
      .deflate(1.5 * stroke)
      .draw(
        canvas,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * stroke
          ..color = rim,
      );
}

void _fill(Canvas canvas, _Outline body, Color top, Color low) {
  body.draw(
    canvas,
    Paint()
      ..shader = ui.Gradient.linear(
        body.outerRect.topCenter,
        body.outerRect.bottomCenter,
        [top, low],
      ),
  );
}

void _brush(Canvas canvas, _Outline body, StudioLight light, double ratio) {
  final material = light.material;
  var strength = light.brush * material.grainStrength;
  if (strength <= 0) return;
  final shader = switch (material.grain) {
    StudioGrain.none => null,
    StudioGrain.brushed => studioBrushShader(ratio),
    StudioGrain.stipple => studioStippleShader(ratio),
  };
  if (shader == null) return;
  // A grain past full strength is drawn again over itself: nothing is held.
  while (strength > 0) {
    body.draw(
      canvas,
      Paint()
        ..shader = shader
        ..color = Color.fromRGBO(0, 0, 0, math.min(strength, 1)),
    );
    strength -= 1;
  }
}

// A mechanical key's skirt: the darker band round its foot, its top lit.
void _skirt(
  Canvas canvas,
  _Outline body,
  double height,
  Color shadow,
  Color edge,
  StudioLight light,
  Color top,
  Color low,
) {
  final box = body.outerRect;
  canvas.save();
  body.clip(canvas);
  // The sides: the cap darkened, deepest at its foot.
  canvas.drawRect(
    box,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          shadow.withValues(alpha: light.castStrength * 0.2),
          shadow.withValues(alpha: light.castStrength * 0.75),
        ],
      ).createShader(box),
  );
  // The top: a smaller face set in from the sides, dished, so it is darker under its top edge and lighter at its foot.
  // On a round key (a circle or a stadium) the dish is round too, set in all round and a little toward the top.
  final round = body.fullRound;
  final face = round
      ? body.roundBox.deflate(height).shift(Offset(0, -0.2 * height))
      : Rect.fromLTRB(
          box.left + height,
          box.top + height * 0.5,
          box.right - height,
          box.bottom - height * 0.9,
        );
  if (!face.isEmpty) {
    final dish = RRect.fromRectAndRadius(
      face,
      Radius.circular(
        round
            ? face.shortestSide / 2
            : math.min(face.shortestSide / 3, height * 1.2),
      ),
    );
    canvas.drawRRect(
      dish,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [low, top],
        ).createShader(face),
    );
    canvas.drawRRect(
      dish,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = light.stroke
        ..color = edge.withValues(alpha: edge.a * 0.7),
    );
  }
  canvas.restore();
}

// A rubber pad's dome: a soft sheen gathered at its crown, its rim rolling away into shade. The sheen is as strong as
// the face is light: a light pad's crown catches the light, a dark one (the graphite main key by day, any dark pad)
// barely does, and keeps only its crisp top edge.
void _dome(
  Canvas canvas,
  _Outline body,
  double amount,
  Color edge,
  Color shadow,
  StudioLight light,
  Color face,
) {
  final box = body.outerRect;
  canvas.save();
  body.clip(canvas);
  // The rim rolls away: a soft shade inside the whole edge.
  canvas.drawPath(
    body.path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = box.shortestSide * 0.22
      ..color = shadow.withValues(alpha: light.castStrength * 0.75 * amount)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, box.shortestSide * 0.1),
  );
  // The crown catches the light: a soft sheen across its upper half.
  final crown = Rect.fromLTRB(
    box.left + box.width * 0.18,
    box.top + box.height * 0.14,
    box.right - box.width * 0.18,
    box.top + box.height * 0.5,
  );
  final sheen = ((face.computeLuminance() - 0.05) / 0.25).clamp(0.0, 1.0);
  if (sheen == 0) {
    canvas.restore();
    return;
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(crown, Radius.circular(crown.height / 2)),
    Paint()
      ..color = edge.withValues(alpha: edge.a * 0.85 * amount * sheen)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, crown.height * 0.3),
  );
  canvas.restore();
}

// A membrane key's printed frame: a fine line set in from its edge, following its outline.
void _printedFrame(
  Canvas canvas,
  _Outline body,
  Color shadow,
  StudioLight light,
  double width,
) {
  final inner = body.deflate(3 * width);
  if (inner.outerRect.isEmpty) return;
  canvas.drawPath(
    inner.path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = shadow.withValues(alpha: light.castStrength * 0.9),
  );
}

// A line [width] wide (a pixel by default) inside the top (or the bottom) edge, following the
// corners: the face and the face moved by [width], filled even-odd and clipped
// to the face, which leaves the crescent between them. No path boolean is
// computed per paint.
void _edgeLine(
  Canvas canvas,
  _Outline body,
  Color color, {
  required bool top,
  double width = 1,
}) {
  if (color.a == 0) return;
  canvas.save();
  body.clip(canvas);
  final path = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(body.path, Offset.zero)
    ..addPath(body.shift(Offset(0, top ? width : -width)).path, Offset.zero);
  canvas.drawPath(path, Paint()..color = color);
  canvas.restore();
}

// A shadow falling inside [body] from its top edge: laid over the body, and a
// soft box taken out of it. Blurred as one outline with a hole, the web's engine
// draws a picture of it for every place a scroll takes it to, and keeps them
// all; a body that is no plain round box is still drawn so.
void _innerShadow(
  Canvas canvas,
  _Outline body,
  Color color, {
  required double drop,
  required double blur,
}) {
  final soft = MaskFilter.blur(BlurStyle.normal, blur);
  final lit = body.shift(Offset(0, drop));
  canvas.save();
  body.clip(canvas);
  if (lit.rrect case final box? when _oneCorner(box)) {
    // The colour is laid down opaque and thinned with the whole layer: thinned
    // first, its soft edge would be rounded twice and step.
    canvas
      ..saveLayer(
        body.outerRect,
        Paint()..color = Color.from(alpha: color.a, red: 0, green: 0, blue: 0),
      )
      ..drawColor(color.withValues(alpha: 1), BlendMode.srcOver)
      ..drawRRect(
        box,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..maskFilter = soft,
      )
      ..restore();
  } else {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(body.outerRect.inflate(blur * 4 + drop))
        ..addPath(lit.path, Offset.zero),
      Paint()
        ..color = color
        ..maskFilter = soft,
    );
  }
  canvas.restore();
}

// Whether [box] has one round corner all four ways: the only kind whose soft
// edge the engine works out without a picture.
bool _oneCorner(RRect box) {
  final r = box.tlRadius;
  return r.x == r.y &&
      r == box.trRadius &&
      r == box.brRadius &&
      r == box.blRadius;
}

/// [StudioSurface] that moves to each new [decoration] on a critically damped
/// spring ([StudioMotion.press], or [motion]), from wherever it is: a press, a
/// release, a focus, a lamp lighting. A new surface mid-way turns from where the
/// surface stands, with no jump back. Under Reduce Motion the change is a
/// short fade, as `RawMotionPolicy` says.
///
/// ```dart
/// AnimatedStudioSurface(decoration: pressed ? resting.copyWith(travel: 1) : resting, child: const Text('Play'))
/// ```
class AnimatedStudioSurface extends StatefulWidget {
  /// [child] on a surface that moves to [decoration].
  const AnimatedStudioSurface({
    super.key,
    required this.decoration,
    this.motion,
    this.style,
    this.states = const {},
    this.seated = false,
    this.child,
  }) : _inBank = false;

  /// A key mounted in a recessed bank. Its outline stays concentric with
  /// the surrounding well as the light, shadow and legend respond to a press.
  const AnimatedStudioSurface.inBank({
    super.key,
    required this.decoration,
    this.motion,
    this.style,
    this.states = const {},
    this.child,
  }) : _inBank = true,
       seated = false;

  final bool _inBank;

  /// Whether the surface is a key that sits in a socket milled into a plate
  /// it stands on ([StudioGroundScope]). On the chassis it stands as it is.
  final bool seated;

  /// The surface to arrive at.
  final StudioDecoration decoration;

  /// How it moves where [style] gives no `motion`; null: the theme's [StudioMotion.press].
  final RawMotion? motion;

  /// The part's style layers, whose `motion` it moves on and which dress its [child] at [states]
  /// ([StudioStyleFace.dress]): builders, alignment and cursor. Null: none.
  final RawStyleOf? style;

  /// The part's states, for [style].
  final Set<WidgetState> states;

  /// What stands on the surface.
  final Widget? child;

  @override
  State<AnimatedStudioSurface> createState() => _AnimatedStudioSurfaceState();
}

class _AnimatedStudioSurfaceState extends State<AnimatedStudioSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..value = 1;
  late StudioDecoration _from = _held(widget.decoration);
  late StudioDecoration _to = _from;

  // A face's own corners as radii at the theme's, so a change of them moves
  // corner by corner on the spring rather than snapping.
  StudioDecoration _held(StudioDecoration face) =>
      face.resolveCorners(StudioTheme.of(context));

  StudioDecoration get _now =>
      StudioDecoration.lerp(_from, _to, _controller.value);

  @override
  void didUpdateWidget(AnimatedStudioSurface old) {
    super.didUpdateWidget(old);
    final next = _held(widget.decoration);
    if (next == _to) return;
    _from = _now;
    _to = next;
    _controller.value = 0;
    (widget.style?.motion ??
            widget.motion ??
            StudioTheme.of(context).motion.press)
        .drive(_controller, 1, mode: RawMotionScope.of(context), effects: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seat =
        widget.seated && StudioGroundScope.of(context) == StudioGround.plate;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => StudioSurface._(
        widget._inBank || seat,
        seat,
        decoration: _now,
        child: child,
      ),
      child: switch ((widget.child, widget.style)) {
        (final child?, final style?) => style.dress(
          context,
          widget.states,
          child,
        ),
        (final child, _) => child,
      },
    );
  }
}

/// A key latched in, in [StudioColors]' light.
extension StudioBacklight on StudioDecoration {
  /// This key's cap, backlit when [latched] in light mode: the cap keeps its tone
  /// (barely warmed), the light leaking round its edge (a lit edge) and
  /// beyond it, with its legend and lamp lit, so a latched key reads lit
  /// rather than filled or switched off beside its bright neighbours. Its
  /// legend still reads. In dark mode the cap stays dark and its legend glows.
  ///
  /// A [focused] latched key keeps this face: the keyboard's light spills
  /// from the gap round it, as round any key.
  StudioDecoration backlitIf(
    StudioColors c,
    bool latched, {
    bool focused = false,
  }) {
    if (!latched || c.brightness == Brightness.dark) return this;
    return copyWith(
      fill: Color.lerp(c.key, c.indicator, 0.05),
      fillLow: Color.lerp(c.key, c.indicator, 0.14),
      edge: c.indicator.withValues(alpha: 0.75),
      glow: c.indicator.withValues(alpha: 0.4),
      focus: focused ? c.focusRing : null,
    );
  }
}

/// The decorations of Studio's three materials in [StudioColors]: what the parts
/// start from.
extension StudioDecorations on StudioColors {
  /// A key's cap at rest.
  StudioDecoration get keyDecoration => StudioDecoration(
    fill: key,
    fillLow: keyLow,
    depth: StudioDepth.raised,
    foreground: onKey,
  );

  /// The main key's cap: brushed graphite, its legend lit (the key itself
  /// gives off no light: amber fills nothing that is not lit).
  StudioDecoration get litKeyDecoration => StudioDecoration(
    fill: litKey,
    fillLow: litKeyLow,
    depth: StudioDepth.raised,
    foreground: onLitKey,
    brushed: true,
  );

  /// A destructive main key's cap: the graphite warmed by the danger light,
  /// so it stands apart from the main key and from the ordinary keys in
  /// light and dark mode, its legend a warm white.
  StudioDecoration get litKeyDangerDecoration => StudioDecoration(
    fill: Color.lerp(litKey, danger, 0.35)!,
    fillLow: Color.lerp(litKeyLow, danger, 0.35)!,
    depth: StudioDepth.raised,
    foreground: const Color(0xFFFFF1EE),
    brushed: true,
  );

  /// A panel module's metal.
  StudioDecoration get panelDecoration => StudioDecoration(
    fill: panel,
    fillLow: panelLow,
    depth: StudioDepth.level,
    radius: 12,
    foreground: legend,
    brushed: true,
  );

  /// A glass display pane.
  StudioDecoration get displayDecoration => StudioDecoration(
    fill: display,
    fillLow: displayLow,
    depth: StudioDepth.sunk,
    radius: 10,
    foreground: onDisplay,
  );

  /// A readout window's glass: dark in dark mode, lit from behind in light mode.
  StudioDecoration get readoutDecoration => StudioDecoration(
    fill: readout,
    fillLow: readoutLow,
    depth: StudioDepth.sunk,
    radius: 5,
    foreground: readoutLit,
  );

  /// A recess that holds keys (a bank, a rail, a slot).
  StudioDecoration get recessDecoration => StudioDecoration(
    fill: Color.lerp(
      slot,
      panelLow,
      brightness == Brightness.dark ? 0.15 : 0.55,
    )!,
    fillLow: Color.lerp(
      slot,
      panel,
      brightness == Brightness.dark ? 0.25 : 0.65,
    )!,
    depth: StudioDepth.sunk,
    radius: 10,
  );
}

/// A part's two style layers ([RawStyleOf]) put on a [StudioDecoration]: the
/// style's `fill` (both tones), its `foreground`, its `edge` for a lit edge,
/// and its `corners` (a step per corner) or its `shape` (a shape wins), each
/// drawn as given. The light and the depths are the look's.
extension StudioStyleFace on RawStyleOf {
  /// [decoration] in these layers' colours and corners.
  StudioDecoration on(StudioDecoration decoration) {
    final fill = backgroundColor;
    final foreground = foregroundColor;
    final edge = edgeLight;
    final corners = this.corners;
    final shape = this.shape;
    // A shape wins over a radius, a radius over corners.
    final radii =
        studioRadiiOf(shape, decoration.radius) ??
        (shape == null ? borderRadius : null);
    final outline = radii == null ? shape : null;
    final iconColor = this.iconColor;
    final relief = depth;
    final shadows = this.shadows;
    if (fill == null &&
        foreground == null &&
        edge == null &&
        corners == null &&
        radii == null &&
        outline == null &&
        iconColor == null &&
        relief == null &&
        shadows == null) {
      return decoration;
    }
    return decoration.copyWith(
      iconColor: iconColor,
      relief: relief,
      shadows: shadows,
      corners: corners,
      borderRadius: radii,
      shape: outline,
      fill: fill,
      fillLow: fill == null
          ? null
          : Color.lerp(fill, const Color(0xFF000000), 0.12),
      foreground: foreground,
      edge: edge,
    );
  }

  /// [base] with these layers' `textStyle` over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// The edge a style's `side` (else its `edge`) lights, or null for the decoration's own. A side or edge the app gives
  /// for every state lights it in every state but an error: there the surface keeps its own edge (the danger colour), and
  /// only a colour the style gives the error state itself is drawn.
  Color? get edgeLight {
    final edge = side?.color ?? sideColor;
    if (edge == null || !states.contains(WidgetState.error)) return edge;
    final calm = RawStyleOf(layers, {...states}..remove(WidgetState.error));
    return (calm.side?.color ?? calm.sideColor) == edge ? null : edge;
  }

  /// [decoration]'s outline and relief from these layers, its colours as they are: the `side` (else the `edge`) lights
  /// its edge as [on] has it, a `shape`, `borderRadius` or `corners` give its corners, `depth` its relief and
  /// `shadows` its shadows. For a part whose `fill` lights something else (a switch's window). Untouched it is
  /// [decoration].
  StudioDecoration frameOn(StudioDecoration decoration) {
    final edge = edgeLight;
    final shape = this.shape;
    final radii =
        studioRadiiOf(shape, decoration.radius) ??
        (shape == null ? borderRadius : null);
    final outline = radii == null ? shape : null;
    final corners = this.corners;
    final relief = depth;
    final shadows = this.shadows;
    if (edge == null &&
        radii == null &&
        outline == null &&
        corners == null &&
        relief == null &&
        shadows == null) {
      return decoration;
    }
    return decoration.copyWith(
      edge: edge,
      borderRadius: radii,
      shape: outline,
      corners: corners,
      relief: relief,
      shadows: shadows,
    );
  }

  /// [decoration] with these layers' `depth` as its relief and their `corners` as its steps: for a part whose colours and
  /// outline are laid round it whole ([studioPartStyled]) while its own surface (a key, a recess, a display) keeps
  /// Studio's colours. Untouched (both null) it is [decoration].
  StudioDecoration reliefOn(StudioDecoration decoration) {
    final relief = depth;
    final corners = this.corners;
    if (relief == null && corners == null) return decoration;
    return decoration.copyWith(relief: relief, corners: corners);
  }

  /// The height of a part whose own is [own]: `minimumSize`'s height in its place (as Studio has read it), held
  /// under `maximumSize`'s, and `fixedSize`'s when it gives one.
  double heightOf(double own) => _held(minimumSize?.height ?? own);

  /// [heightOf], taller as the reader's text size makes Studio's body line taller: the height of a part that holds a
  /// line of words, so every control in a row grows alike and none cuts its words. A `fixedSize` or `maximumSize`
  /// holds it as given.
  double grownHeightOf(BuildContext context, double own) => _held(
    RawControlBox.grownHeight(
      context,
      minimumSize?.height ?? own,
      StudioTheme.of(context).textTheme.body,
    ),
  );

  // [height] under `maximumSize`'s, and `fixedSize`'s when it gives one.
  double _held(double height) {
    final most = maximumSize?.height;
    final held = most == null ? height : math.min(height, most);
    final fixed = fixedSize?.height;
    return fixed != null && fixed.isFinite ? fixed : held;
  }

  /// [box], its least height taller as the reader's text size grows ([grownHeightOf]).
  BoxConstraints grownBox(BuildContext context, Size least) {
    final own = box(least);
    final height = math.min(
      own.maxHeight,
      RawControlBox.grownHeight(
        context,
        own.minHeight,
        StudioTheme.of(context).textTheme.body,
      ),
    );
    return own.copyWith(minHeight: math.max(own.minHeight, height));
  }

  /// The surface's box for a part whose own least size is [least]: at least `minimumSize` (else [least]) and at most
  /// `maximumSize`; a side of `fixedSize` holds that side within them (an infinite side leaves it free), as
  /// Material's `ButtonStyle` holds them.
  BoxConstraints box(Size least) {
    final min = minimumSize ?? least;
    final most = maximumSize ?? Size.infinite;
    var sizes = BoxConstraints(
      minWidth: min.width,
      minHeight: min.height,
      maxWidth: math.max(min.width, most.width),
      maxHeight: math.max(min.height, most.height),
    );
    final fixed = fixedSize;
    if (fixed != null) {
      final held = sizes.constrain(fixed);
      if (fixed.width.isFinite) {
        sizes = sizes.copyWith(minWidth: held.width, maxWidth: held.width);
      }
      if (fixed.height.isFinite) {
        sizes = sizes.copyWith(minHeight: held.height, maxHeight: held.height);
      }
    }
    return sizes;
  }

  /// [own] (a part's own constraints) under these layers' sizes: `minimumSize` raises its least, `maximumSize` takes
  /// the place of its most, and a side of `fixedSize` holds it to that side (within the rest). Untouched it is [own].
  BoxConstraints within(BoxConstraints own) {
    final least = minimumSize;
    final most = maximumSize;
    final fixed = fixedSize;
    if (least == null && most == null && fixed == null) return own;
    var minWidth = least?.width ?? own.minWidth;
    var minHeight = least?.height ?? own.minHeight;
    var maxWidth = math.max(minWidth, most?.width ?? own.maxWidth);
    var maxHeight = math.max(minHeight, most?.height ?? own.maxHeight);
    if (fixed != null && fixed.width.isFinite) {
      minWidth = maxWidth = fixed.width.clamp(minWidth, maxWidth);
    }
    if (fixed != null && fixed.height.isFinite) {
      minHeight = maxHeight = fixed.height.clamp(minHeight, maxHeight);
    }
    return BoxConstraints(
      minWidth: minWidth,
      maxWidth: maxWidth,
      minHeight: minHeight,
      maxHeight: maxHeight,
    );
  }

  /// The size of a part that has one of its own ([own]): held under `maximumSize`, a side of `fixedSize` in place of
  /// its own.
  Size size(Size own) {
    final most = maximumSize;
    final fixed = fixedSize;
    var out = most == null
        ? own
        : Size(
            math.min(own.width, most.width),
            math.min(own.height, most.height),
          );
    if (fixed != null) {
      out = Size(
        fixed.width.isFinite ? fixed.width : out.width,
        fixed.height.isFinite ? fixed.height : out.height,
      );
    }
    return out;
  }

  /// [content] as these layers dress it at [states]: the `foregroundBuilder` round it, placed at `alignment` where
  /// one is given, the `backgroundBuilder` under it, and the style's `mouseCursor` over it.
  Widget dress(BuildContext context, Set<WidgetState> states, Widget content) {
    var out = content;
    final foreground = foregroundBuilder;
    if (foreground != null) out = foreground(context, states, out);
    final at = alignment;
    if (at != null) {
      out = Align(alignment: at, widthFactor: 1, heightFactor: 1, child: out);
    }
    final background = backgroundBuilder;
    if (background != null) out = background(context, states, out);
    final cursor = mouseCursor;
    if (cursor != null) out = MouseRegion(cursor: cursor, child: out);
    return out;
  }
}

/// A status dot.
/// An indicator lamp: a dimple of unlit glass when off (in dark mode its bezel
/// catches the light, so it still reads as a lamp); lit, a small amber light
/// that glows. It warms up and goes dark on a spring.
///
/// ```dart
/// StudioLamp(on: recording, color: colors.danger)
/// ```
class StudioLamp extends StatefulWidget {
  /// A lamp, lit when [on].
  const StudioLamp({
    super.key,
    required this.on,
    this.color,
    this.size = StudioMetrics.lampSize,
    this.style,
  });

  /// Whether it is lit.
  final bool on;

  /// Its light; the style's `fill`, else the theme's indicator, when null.
  final Color? color;

  /// Its style, over [StudioComponentThemes.lamp]: `fill` is its light, `edge` its bezel.
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize` and `fixedSize`.
  final StudioStyle? style;

  /// Its diameter.
  final double size;

  @override
  State<StudioLamp> createState() => _StudioLampState();
}

class _StudioLampState extends State<StudioLamp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lit = AnimationController(
    vsync: this,
    value: widget.on ? 1 : 0,
  );

  @override
  void didUpdateWidget(StudioLamp old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) {
      _lit.springTo(
        widget.on ? 1 : 0,
        RawMotionPolicy.of(context).effects(
          dampingRatio: StudioTheme.of(context).motion.lamp.dampingRatio,
          stiffness: StudioTheme.of(context).motion.lamp.stiffness,
        ),
      );
    }
  }

  @override
  void dispose() {
    _lit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final colors = theme.colors;
    final layered = RawStyleOf(
      [widget.style, theme.components.lamp],
      {if (widget.on) WidgetState.selected},
    );
    final light = widget.color ?? layered.backgroundColor ?? colors.indicator;
    // A style's sizes hold its diameter; it stays round in any box.
    return SizedBox.fromSize(
      size: layered.box(Size.zero).constrain(Size.square(widget.size)),
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _LampPainter(
            lit: _lit,
            light: light,
            off: colors.lampOff,
            edge: colors.edgeLight,
            bezel: layered.sideColor ?? colors.lampEdge,
            night: colors.brightness == Brightness.dark,
            form: theme.lamp,
          ),
        ),
      ),
    );
  }
}

class _LampPainter extends CustomPainter {
  _LampPainter({
    required this.lit,
    required this.light,
    required this.off,
    required this.edge,
    required this.bezel,
    required this.night,
    required this.form,
  }) : super(repaint: lit);

  final Animation<double> lit;
  final Color light;
  final Color off;
  final Color edge;
  final Color bezel;
  final bool night;
  final StudioLampForm form;

  @override
  void paint(Canvas canvas, Size size) {
    final t = lit.value.clamp(0.0, 1.0);
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    if (form.shape != StudioLampShape.round) {
      _paintShaped(canvas, t, c, r);
      return;
    }
    // The bezel: the dimple's lower lip catches the light.
    canvas.drawCircle(c.translate(0, 0.75), r, Paint()..color = edge);
    // Off: unlit glass in its dimple, shaded from above. By night a dark
    // dimple; by day pale smoked glass, so an unlit lamp never reads as a
    // dark dot beside a lit one.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(0, -r * 0.25),
          r,
          night
              ? [
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.08)!,
                  Color.lerp(off, const Color(0xFF000000), 0.55)!,
                ]
              : [
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.6)!,
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.12)!,
                ],
        ),
    );
    // By night the dimple's bezel catches the light round the dark glass,
    // standing out from the metal, so an unlit lamp still reads as a lamp. It fades
    // as the glass lights, which covers it.
    if (night && t < 1) {
      final w = r * 0.25 < 1 ? 1.0 : r * 0.25;
      canvas.drawCircle(
        c,
        r - w / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = bezel.withValues(alpha: bezel.a * (1 - t)),
      );
    }
    if (t == 0) {
      if (form.faceted) _facets(canvas, c, r, t);
      return;
    }
    // Lit: the glow round it, then the light itself, hot at its heart.
    if (form.glow > 0) {
      final g = form.glow;
      canvas.drawCircle(
        c,
        g == 1 ? r * 1.6 : r * (1 + 0.6 * g),
        Paint()
          ..color = light.withValues(
            alpha: ((night ? 0.45 : 0.32) * t * g).clamp(0.0, 1.0),
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            g == 1 ? r * 0.9 : r * 0.9 * g,
          ),
      );
    }
    final hot = Color.lerp(light, const Color(0xFFFFFFFF), 0.75)!;
    final deep = Color.lerp(light, const Color(0xFF000000), 0.25)!;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(-r * 0.12, -r * 0.2),
          r,
          [
            hot.withValues(alpha: t),
            light.withValues(alpha: t),
            deep.withValues(alpha: t),
          ],
          [0, 0.45, 1],
        ),
    );
    if (form.faceted) _facets(canvas, c, r, t);
  }

  // A jewel lens: facets in turn catching and losing the light, a glint high on the start side.
  void _facets(Canvas canvas, Offset c, double r, double t) {
    const facets = 8;
    for (var i = 0; i < facets; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / facets;
      final wedge = Path()
        ..moveTo(c.dx, c.dy)
        ..arcTo(
          Rect.fromCircle(center: c, radius: r * 0.92),
          a,
          2 * math.pi / facets,
          false,
        )
        ..close();
      canvas.drawPath(
        wedge,
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
                  .withValues(alpha: i.isEven ? 0.1 + 0.08 * t : 0.12),
      );
    }
    canvas.drawCircle(
      c,
      r * 0.92,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      c.translate(-r * 0.32, -r * 0.36),
      r * 0.16,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55 + 0.3 * t),
    );
  }

  // A square, a bar or a ring: the same dimple, glass and light on the form's outline.
  void _paintShaped(Canvas canvas, double t, Offset c, double r) {
    final Path outline;
    switch (form.shape) {
      case StudioLampShape.square:
        outline = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: c, radius: r),
              Radius.circular(r * 0.22),
            ),
          );
      case StudioLampShape.bar:
        outline = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: c, width: 2 * r, height: 0.9 * r),
              Radius.circular(r * 0.2),
            ),
          );
      case StudioLampShape.ring:
        outline = Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCircle(center: c, radius: r))
          ..addOval(Rect.fromCircle(center: c, radius: r * 0.48));
      case StudioLampShape.round:
        outline = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    }
    final box = outline.getBounds();
    canvas.drawPath(
      outline.shift(const Offset(0, 0.75)),
      Paint()..color = edge,
    );
    canvas.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.linear(
          box.topCenter,
          box.bottomCenter,
          night
              ? [
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.08)!,
                  Color.lerp(off, const Color(0xFF000000), 0.55)!,
                ]
              : [
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.6)!,
                  Color.lerp(off, const Color(0xFFFFFFFF), 0.12)!,
                ],
        ),
    );
    if (night && t < 1) {
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, r * 0.2)
          ..color = bezel.withValues(alpha: bezel.a * (1 - t)),
      );
    }
    if (form.faceted) _facets(canvas, c, r, t);
    if (t == 0) return;
    if (form.glow > 0) {
      canvas.drawPath(
        outline,
        Paint()
          ..color = light.withValues(
            alpha: ((night ? 0.45 : 0.32) * t * form.glow).clamp(0.0, 1.0),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.9 * form.glow),
      );
    }
    final hot = Color.lerp(light, const Color(0xFFFFFFFF), 0.75)!;
    final deep = Color.lerp(light, const Color(0xFF000000), 0.25)!;
    canvas.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(-r * 0.12, -r * 0.2),
          math.max(box.width, box.height) / 2,
          [
            hot.withValues(alpha: t),
            light.withValues(alpha: t),
            deep.withValues(alpha: t),
          ],
          [0, 0.45, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      old.form != form ||
      old.light != light ||
      old.off != off ||
      old.edge != edge ||
      old.bezel != bezel ||
      old.night != night;
}

/// A value display for figures.
/// A readout window: in dark mode dark glass, its figures glowing in the
/// indicator light; in light mode pale glass lit from behind, its figures the
/// indicator deepened to read there. Tabular figures, so they never jitter
/// as they change.
///
/// ```dart
/// StudioReadout('1:24:05')
/// ```
class StudioReadout extends StatelessWidget {
  /// A window showing [text].
  const StudioReadout(
    this.text, {
    super.key,
    this.unit,
    this.color,
    this.style,
    this.minWidth = 0,
    this.semanticsLabel,
  });

  /// The figures.
  final String text;

  /// A small unit after them (`%`, `dB`).
  final Widget? unit;

  /// Their light; the style's `foreground`, else the theme's [StudioColors.readoutLit], when null.
  final Color? color;

  /// Its style, over [StudioComponentThemes.readout]: `textStyle` over the theme's readout figures, `foreground` their
  /// light, `fill` and `edge` the glass, `padding` round the figures.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  /// The least width of the window, so a changing figure keeps its frame.
  final double minWidth;

  /// What a screen reader says in place of the figures.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([style, theme.components.readout], const {});
    final light = color ?? layered.foregroundColor ?? theme.colors.readoutLit;
    final base = theme.textTheme.readout
        .merge(layered.textStyle)
        .copyWith(color: light, shadows: theme.readoutGlow(light));
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: ConstrainedBox(
        constraints: layered.within(BoxConstraints(minWidth: minWidth)),
        child: StudioSurface(
          decoration: layered.on(
            theme.colors.readoutDecoration.copyWith(
              radius: StudioTheme.of(context).radiusSmall,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: StudioSpacing.small + 2,
                  vertical: StudioSpacing.tight,
                ),
            child:
                theme.display.figures == StudioFigures.segments &&
                    studioHasSegments(text)
                ? _segments(context, theme, base, light)
                : Text.rich(
                    TextSpan(
                      text: text,
                      children: [
                        if (unit != null)
                          studioSpanOf(
                            unit!,
                            // A thin space parts the figure from its unit.
                            prefix: '\u2009',
                            style: base.copyWith(
                              fontSize: (base.fontSize ?? 20) * 0.6,
                            ),
                          ),
                      ],
                    ),
                    style: base,
                    // Figures in a window run left to right in every language,
                    // as a display's do: a sign before its number, a unit after.
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                  ),
          ),
        ),
      ),
    );
  }

  // The figures as seven-segment digits, the unit after them in the readout face; set at the line's height so the
  // window stands as tall as with figures in the face.
  Widget _segments(
    BuildContext context,
    StudioThemeData theme,
    TextStyle base,
    Color light,
  ) {
    final line =
        MediaQuery.textScalerOf(context).scale(base.fontSize ?? 20) *
        (base.height ?? 1.2);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.centerRight,
        widthFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StudioSegmentFigures(
              text: text,
              height: line,
              color: light,
              unlit: theme.display.unlitOn(theme.colors),
              glow: theme.display.glow,
            ),
            if (unit != null)
              Text.rich(
                studioSpanOf(
                  unit!,
                  prefix: '\u2009',
                  style: base.copyWith(fontSize: (base.fontSize ?? 20) * 0.6),
                ),
                maxLines: 1,
              ),
          ],
        ),
      ),
    );
  }
}

/// A machined groove across a panel: a dark cut with its lower lip catching
/// the light. Rows on a panel are parted by one.
///
/// ```dart
/// const StudioGroove()
/// ```
class StudioGroove extends StatelessWidget {
  /// A groove across its width, [indent] in from its start.
  const StudioGroove({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.groove].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// How far in from the start it begins.
  final double indent;

  /// How far in from the end it stops.
  final double endIndent;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.groove,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final colors = StudioTheme.of(context).colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: SizedBox(
        height: 2,
        child: Column(
          children: [
            Expanded(child: ColoredBox(color: colors.groove)),
            Expanded(child: ColoredBox(color: colors.edgeLight)),
          ],
        ),
      ),
    );
  }
}

/// A label.
/// An engraved legend on the metal: small capitals with tracking where the
/// script has capitals (Latin, Greek, Cyrillic), and its own natural form
/// where it has none (Arabic, Hebrew, CJK, Thai), never forced spacing.
///
/// ```dart
/// const StudioLegend(Text('Audio quality'))
/// ```
class StudioLegend extends StatelessWidget {
  /// [text] as a legend.
  const StudioLegend(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.maxLines = 1,
  });

  /// The text, written in sentence case: a [Text] is set in the legend's capitals; any other widget is laid out as
  /// given in the legend's style.
  final Widget text;

  /// Its style, over [StudioComponentThemes.legend]: `textStyle` over the theme's legend, `foreground` its text colour.
  ///
  /// Reads only `foreground` and `textStyle`.
  final StudioStyle? style;

  /// Their text colour; the style's `foreground`, else the theme's muted legend, when null.
  final Color? color;

  /// The most lines it takes, cut with an ellipsis past them; null wraps it
  /// onto as many as its text needs.
  final int? maxLines;

  /// Whether [text]'s script has capitals.
  static bool hasCapitals(String text) =>
      text.toUpperCase() != text.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final plain = studioPlainText(text);
    final capitals = hasCapitals(plain ?? '');
    final layered = RawStyleOf([style, theme.components.legend], const {});
    final base = theme.textTheme.legend.merge(layered.textStyle);
    final ink = color ?? layered.foregroundColor ?? base.color;
    final print = theme.legend.shadows(
      theme.colors,
      ink ?? theme.colors.legendMuted,
    );
    final shown = capitals
        ? base.copyWith(color: ink, shadows: print)
        : base.copyWith(
            color: ink,
            shadows: print,
            letterSpacing: 0,
            fontSize: (base.fontSize ?? 12) + 1,
          );
    // A plain Text is set in capitals; rich text and other widgets keep their own case.
    final Widget words = switch (text) {
      Text(:final data?, :final style, :final semanticsLabel) when capitals =>
        Text(
          upperCaseFor(data, Localizations.maybeLocaleOf(context)),
          style: style,
          semanticsLabel: semanticsLabel ?? data,
        ),
      _ => text,
    };
    return StudioSlotText(
      words,
      style: shown,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      semanticsLabel: plain,
    );
  }
}
