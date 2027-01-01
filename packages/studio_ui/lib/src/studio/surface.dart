/// The surfaces that all of Studio is drawn with ([StudioSurface], [AnimatedStudioSurface] and [StudioDecoration]), and
/// [StudioLamp], [StudioReadout], [StudioGroove] and [StudioLegend].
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

/// Whether a surface is lower than what is round it, level with it or higher.
enum StudioDepth {
  /// Lower, with a shadow inside at its top, as of a text field or a card.
  sunk,

  /// Level, as of a panel or a bar.
  level,

  /// Higher, with a shadow below it, as of a button. A press moves it down.
  raised,
}

/// How a surface looks: its colours, corners, height and light. [StudioSurface] draws it, and [AnimatedStudioSurface]
/// moves from one to the next.
@immutable
class StudioDecoration with Diagnosticable {
  /// A surface that goes from [fill] at the top to [fillLow] at the bottom.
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

  /// The colour at the top.
  final Color fill;

  /// The colour at the bottom.
  final Color fillLow;

  /// Whether it is lower, level or higher.
  final StudioDepth depth;

  /// The colour of the text and icons on it; null leaves them as they are.
  final Color? foreground;

  /// The radius of its corners; 6 is that of a button.
  final double radius;

  /// A radius for each corner as a step of the theme's [StudioThemeData.shapeScheme]; null, or a corner left null, uses
  /// [radius].
  final RawCorners? corners;

  /// A radius for each corner, which comes before [corners] and [radius]. `double.infinity` makes a round end.
  final BorderRadiusGeometry? borderRadius;

  /// Any other outline, as a bevel, which comes before [borderRadius], [corners] and [radius]. The shadows and the
  /// light follow it.
  final ShapeBorder? shape;

  /// How far a higher surface is pressed down, from 0 to 1.
  final double travel;

  /// The colour of the light round it; transparent for none.
  final Color glow;

  /// The colour of a line along its edge; transparent for none.
  final Color edge;

  /// The colour of a light inside a lower surface along its edge, as red for an error; transparent for none.
  final Color recessGlow;

  /// The colour of the light of the keyboard focus; transparent for none. It shines round a button, inside a text
  /// field, and behind a surface with a [presence] of 0.
  final Color focus;

  /// Whether it has the grain of brushed metal, by [StudioThemeData.textureStrength].
  final bool brushed;

  /// How visible the surface is, from 0 to 1. At 0 only the light of [focus] shows, as for a button without a surface.
  final double presence;

  /// The colour of the icons on it; null uses [foreground].
  final Color? iconColor;

  /// How deep or high it is, compared with the theme's: 1 is the same and 0 is flat. Null uses 1.
  final double? relief;

  /// Shadows in place of the one that Studio draws below a level or higher surface. The shadow inside a lower one
  /// stays. Null keeps Studio's.
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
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

  /// A copy with [corners] turned into the radii of the theme's [StudioThemeData.shapeScheme]. [StudioSurface] does
  /// this by itself.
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
      RawCorner.full => scale.fullMaxRadius ?? double.infinity,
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

  /// The step between [a] and [b] at [t].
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

/// The light that surfaces are drawn in: how dark shadows and how bright edges are, from the theme.
@immutable
class StudioLight {
  /// A light for [colors]. [brush] and [depth] are 1 for Studio's own.
  const StudioLight({
    required this.colors,
    required this.brush,
    required this.highContrast,
    this.cornerStyle = RawCornerStyle.round,
    this.stroke = 1,
    this.depth = 1,
    this.material = StudioPanelMaterial.brushed,
    this.keyForm = StudioKeyForm.cap,
  }) : _dish = 1;

  const StudioLight._({
    required this.colors,
    required this.brush,
    required this.highContrast,
    required this.cornerStyle,
    required this.stroke,
    required this.depth,
    required this.material,
    required this.keyForm,
    required this._dish,
  });

  /// The light for [context], from its theme. With high contrast the grain is gone and every surface has an outline.
  factory StudioLight.of(BuildContext context) {
    final theme = StudioTheme.of(context);
    final high = MediaQuery.maybeHighContrastOf(context) ?? false;
    // In dark mode the grain catches less light: on dark metal the same brush
    // would read as coarse static over a wide panel.
    final room = theme.colors.brightness == Brightness.dark ? 0.6 : 0.8;
    final shape = theme.shapeScheme;
    return StudioLight._(
      colors: theme.colors,
      brush: high ? 0 : theme.textureStrength * room,
      highContrast: high,
      cornerStyle: shape.corners.style,
      stroke: shape.stroke ?? 1,
      depth: shape.depth ?? 1,
      material: theme.panel,
      keyForm: theme.key,
      dish: math.min(
        1,
        theme.radiusKey / StudioThemeData.defaultShapeScheme.corners.medium,
      ),
    );
  }

  /// The theme's colours.
  final StudioColors colors;

  /// How strong the grain of brushed metal is.
  final double brush;

  /// Whether every surface has an outline, for high contrast.
  final bool highContrast;

  /// The form of the corners, from the theme's [RawShapeScheme].
  final RawCornerStyle cornerStyle;

  /// The width of the lines, from the theme's [RawShapeScheme.stroke]; 1 by default.
  final double stroke;

  /// How deep and high surfaces are, from the theme's [RawShapeScheme.depth]: 1 is Studio's own and 0 is flat.
  final double depth;

  /// What the panels are made of.
  final StudioPanelMaterial material;

  /// The form of the buttons.
  final StudioKeyForm keyForm;

  // How round the dish in a key is against Studio's own: squarer in a theme
  // whose keys are.
  final double _dish;

  // This light with the relief at [depth].
  StudioLight _withDepth(double depth) => StudioLight._(
    colors: colors,
    brush: brush,
    highContrast: highContrast,
    cornerStyle: cornerStyle,
    stroke: stroke,
    depth: depth,
    material: material,
    keyForm: keyForm,
    dish: _dish,
  );

  // This light at [face]'s own relief, where its style gives one.
  StudioLight _for(StudioDecoration face) =>
      face.relief == null ? this : _withDepth(depth * face.relief!);

  bool get _night => colors.brightness == Brightness.dark;

  /// How dark the shadow below a higher surface is.
  double get castStrength => _night ? 0.62 : 0.26;

  /// How dark the shadow inside a lower surface is.
  double get innerStrength => _night ? 0.85 : 0.52;

  // Dark glass in dark mode: how much of the edge light it reflects high up,
  // and how much the wall inside its lower lip catches.
  double get _sheen => _night ? 0.8 : 0;
  double get _lowerWall => _night ? 1.6 : 0;

  // How much of the edge light a recess's lower lip catches: in dark mode the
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
      other.keyForm == keyForm &&
      other._dish == _dish;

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
    _dish,
  );
}

/// Draws [decoration] behind [child]. All of Studio is drawn with it, so a component of your own can look the same.
///
/// Shadows and light fall outside of its size. Leave a space of 6 round it where something could cut them off.
///
/// ```dart
/// StudioSurface(decoration: StudioDecoration(fill: colors.key, fillLow: colors.keyLow, depth: StudioDepth.raised), child: const Text('Key'))
/// ```
class StudioSurface extends StatelessWidget {
  /// [child] on a surface.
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

  /// How the surface looks.
  final StudioDecoration decoration;

  /// The content on the surface.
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
    final content = _inked(face, child);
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

// [child] in the colours of the words and signs on [face].
Widget? _inked(StudioDecoration face, Widget? child) =>
    child == null || (face.foreground == null && face.iconColor == null)
    ? child
    : IconTheme.merge(
        data: IconThemeData(color: face.iconColor ?? face.foreground),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: face.foreground),
          child: child,
        ),
      );

/// A sheet's surface and its content, cut to round corners. Not exported.
///
/// It looks like a square [StudioSurface] in a clip, but a browser would compile a program for each thing drawn in that
/// clip as the first sheet opens. This is drawn like a panel, with what the page has already.
class StudioSheetSurface extends StatelessWidget {
  /// The surface of a sheet.
  const StudioSheetSurface({
    super.key,
    required this.decoration,
    required this.radius,
    required this.standing,
    required this.clipper,
    required this.child,
  });

  /// How the surface looks, with no corners of its own.
  final StudioDecoration decoration;

  /// The radius of the corners.
  final double radius;

  /// Whether the sheet stands on the screen's edge: its lower corners are square.
  final bool standing;

  /// The corners of a style, in place of [radius]. If null, those of the design
  /// system.
  final CustomClipper<RRect>? clipper;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final face = decoration.resolveCorners(StudioTheme.of(context));
    final light = StudioLight.of(context)._for(face);
    final corner = Radius.circular(radius);
    final corners = BorderRadius.vertical(
      top: corner,
      bottom: standing ? Radius.zero : corner,
    );
    return CustomPaint(
      painter: _SheetFace(
        face,
        light,
        MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        corners,
        clipper,
        Directionality.maybeOf(context),
      ),
      child: ClipRRect(
        clipper: clipper,
        borderRadius: corners,
        child: _inked(face, child),
      ),
    );
  }
}

class _SheetFace extends CustomPainter {
  _SheetFace(
    this.face,
    this.light,
    this.ratio,
    this.corners,
    this.clipper,
    this.textDirection,
  );

  final StudioDecoration face;
  final StudioLight light;
  final double ratio;
  final BorderRadius corners;
  final CustomClipper<RRect>? clipper;
  final TextDirection? textDirection;

  // Whether it is a flat plate that covers whatever a [StudioSurface] draws under it.
  bool get _isPlate =>
      clipper == null &&
      face.shape == null &&
      face.borderRadius == null &&
      face.radius == 0 &&
      face.depth == StudioDepth.level &&
      face.presence == 1 &&
      face.fill.a == 1 &&
      face.fillLow.a == 1 &&
      face.edge.a == 0 &&
      face.focus.a == 0 &&
      !light.highContrast;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    if (!_isPlate) {
      canvas
        ..save()
        ..clipRRect(clipper?.getClip(size) ?? corners.toRRect(box));
      _paintFace(canvas, box, face, light, ratio, false, textDirection);
      canvas.restore();
      return;
    }
    final corner = corners.topLeft;
    final standing = corners.bottomLeft == Radius.zero;
    // Four round corners take a program that a page has; the lower two are below the
    // screen's edge.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(0, 0, box.right, box.bottom + (standing ? corner.y : 0)),
      corner,
    );
    canvas.save();
    if (standing) {
      canvas.clipRect(
        Rect.fromLTRB(-1, -1, box.right + 1, box.bottom),
        doAntiAlias: false,
      );
    }
    canvas.drawRRect(
      body,
      Paint()
        ..shader = RawGradient.linear(box.topCenter, box.bottomCenter, [
          face.fill,
          face.fillLow,
        ]),
    );
    if (face.brushed) _brush(canvas, _Outline.rrect(body), light, ratio);
    // The top edge catches the light.
    canvas
      ..clipRect(
        Rect.fromLTRB(-1, -1, box.right + 1, light.stroke),
        doAntiAlias: false,
      )
      ..drawRRect(body, Paint()..color = _levelEdge(face, light))
      ..restore();
  }

  @override
  bool shouldRepaint(_SheetFace old) =>
      old.face != face ||
      old.light != light ||
      old.ratio != ratio ||
      old.corners != corners ||
      old.textDirection != textDirection ||
      (clipper == null
          ? old.clipper != null
          : old.clipper == null || clipper!.shouldReclip(old.clipper!));
}

// The light along the top edge of a level face.
Color _levelEdge(StudioDecoration face, StudioLight light) {
  final edge = light.colors.edgeLight;
  final sheen = face.brushed ? light.material.sheen : 1.0;
  return sheen == 1
      ? edge
      : edge.withValues(alpha: (edge.a * sheen).clamp(0.0, 1.0));
}

/// Draws a [StudioDecoration], for a component with a painter of its own.
class StudioDecorationPainter extends CustomPainter {
  /// A painter for [decoration] in [light].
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

  /// How the surface looks.
  final StudioDecoration decoration;

  /// The light it is drawn in.
  final StudioLight light;

  /// The device's pixel ratio, for the grain.
  final double ratio;

  /// The text direction, for corners that begin at the start; null is from left to right.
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

/// Draws [decoration] in [light] over [rect], for a painter of your own.
void paintStudioDecoration(
  Canvas canvas,
  Rect rect,
  StudioDecoration decoration,
  StudioLight light, {
  double ratio = 1,
  TextDirection? textDirection,
}) => _paintFace(canvas, rect, decoration, light, ratio, false, textDirection);

/// The colour of the light of the keyboard focus: the brighter one of the theme's focus and accent colours.
Color studioFocusLight(StudioColors c) =>
    c.focusRing.computeLuminance() >= c.indicator.computeLuminance()
    ? c.focusRing
    : c.indicator;

/// What components stand on, for [StudioGroundScope].
enum StudioGround {
  /// The background of the page, which is the default.
  chassis,

  /// A metal surface, as of a panel, a dialog or a sheet.
  plate,

  /// The surface of a card, as [StudioDisplay].
  glass,
}

/// Tells the components in it what they stand on: a button on a metal surface has a narrow gap round it. [StudioPanel]
/// and Studio's dialogs and sheets do this by themselves; use it for a metal surface of your own.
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

  /// What the components in it stand on.
  final StudioGround ground;

  /// What [context] stands on; [StudioGround.chassis] when nothing says.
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
// As much of a shader's colours as they are opaque.
const _whole = Color(0xFFFFFFFF);

// Three colours, one below the other, for the light along an edge.
typedef _Fade = ({double top, double foot, List<Color> colors});

const _fadeStops = [0.0, 0.55, 1.0];

@immutable
class _Outline {
  const _Outline.rrect(RRect this.rrect)
    : shape = null,
      box = null,
      direction = null,
      out = 0;

  const _Outline.shape(
    ShapeBorder this.shape,
    Rect this.box,
    this.direction, [
    this.out = 0,
  ]) : rrect = null;

  final RRect? rrect;
  final ShapeBorder? shape;
  final Rect? box;
  final TextDirection? direction;

  // How far outside [box] it runs; inside, below 0.
  final double out;

  Rect get outerRect => rrect?.outerRect ?? box!.inflate(out);

  double get height => outerRect.height;

  _Outline shift(Offset by) => rrect != null
      ? _Outline.rrect(rrect!.shift(by))
      : _Outline.shape(shape!, box!.shift(by), direction, out);

  // Round a corner it has that corner's own shape: square round a square one.
  _Outline inflate(double by) => rrect != null
      ? _Outline.rrect(RawCornerBorder.outsetRRect(rrect!, by))
      : _Outline.shape(shape!, box!, direction, out + by);

  _Outline deflate(double by) => inflate(-by);

  // Its roundest corner's radius; null: a shape with none to read.
  double? get corner {
    final own = shape;
    final RRect round;
    if (rrect case final r?) {
      round = r;
    } else if (own is RawCornerBorder) {
      round = own.borderRadius.resolve(direction).toRRect(box!);
    } else {
      return null;
    }
    return [
      round.tlRadiusX,
      round.trRadiusX,
      round.blRadiusX,
      round.brRadiusX,
    ].reduce(math.max);
  }

  Path get path => rrect != null ? (Path()..addRRect(rrect!)) : _shapePath;

  Path get _shapePath =>
      _drawnShape!.getOuterPath(outerRect, textDirection: direction);

  // [shape] as it is that far outside; null for a rounded rectangle.
  ShapeBorder? get _drawnShape =>
      (out == 0 ? null : RawCornerBorder.maybeFrom(shape))?.outset(
        EdgeInsets.all(out),
      ) ??
      shape;

  RRect get _soft => rrect ?? RRect.fromRectXY(outerRect, 0, 0);

  void draw(Canvas canvas, Paint paint) => rrect != null
      ? canvas.drawRRect(rrect!, paint)
      : canvas.drawPath(path, paint);

  void clip(Canvas canvas) => rrect != null
      ? canvas.clipRRect(RawClipRRect.outlineOf(rrect!))
      : canvas.clipPath(path);

  // Its shadow in [color], or in [fade]'s colours, as soft as [sigma].
  void cast(Canvas canvas, Color color, double sigma, {_Fade? fade}) => _faded(
    canvas,
    fade,
    (box, shader) => paintSoftShadow(
      canvas,
      box,
      color: color,
      sigma: sigma,
      shape: _drawnShape,
      textDirection: direction,
      shader: shader,
    ),
  );

  // A soft line [width] wide along it.
  void glow(
    Canvas canvas,
    Color color,
    double width,
    double sigma, {
    _Fade? fade,
  }) => _faded(
    canvas,
    fade,
    (box, shader) => paintSoftBorder(
      canvas,
      box,
      color: color,
      width: width,
      sigma: sigma,
      shape: _drawnShape,
      textDirection: direction,
      shader: shader,
    ),
  );

  // With a [fade], [draw] has the box at the canvas's own corner: a page that scrolls
  // then draws the same points again.
  void _faded(
    Canvas canvas,
    _Fade? fade,
    void Function(RRect box, Shader? shader) draw,
  ) {
    if (fade == null) return draw(_soft, null);
    final at = _soft.outerRect.topLeft;
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    draw(
      _soft.shift(-at),
      RawGradient.linear(
        Offset(0, fade.top - at.dy),
        Offset(0, fade.foot - at.dy),
        fade.colors,
        _fadeStops,
      ),
    );
    canvas.restore();
  }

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
  if (shape != null) {
    final round = RawCornerBorder.maybeRRect(
      shape,
      rect,
      textDirection: direction,
    );
    return round != null
        ? _Outline.rrect(round)
        : _Outline.shape(shape, rect, direction);
  }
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

/// [child] with [room] round it, on a surface with [decoration]. When there is too little room to keep clear of the
/// corners and the edge, the child is cut to their shape, as a picture that fills a panel.
class StudioFlush extends StatelessWidget {
  /// [child] with [room] round it, cut to the shape of [decoration] where needed.
  const StudioFlush({
    super.key,
    required this.decoration,
    required this.room,
    required this.child,
  });

  /// How the surface behind it looks.
  final StudioDecoration decoration;

  /// The space round [child].
  final EdgeInsetsGeometry room;

  /// The content on the surface.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final light = StudioLight.of(context);
    final direction = Directionality.of(context);
    final clipper = _FlushClipper(
      decoration.resolveCorners(StudioTheme.of(context)),
      direction,
      light.cornerStyle,
      light.stroke,
    );
    final flush = clipper.cuts(room.resolve(direction));
    return ClipPath(
      clipper: flush ? clipper : null,
      clipBehavior: flush ? Clip.antiAlias : Clip.none,
      child: Padding(padding: room, child: child),
    );
  }
}

class _FlushClipper extends CustomClipper<Path> {
  const _FlushClipper(this.face, this.direction, this.style, this.line);

  final StudioDecoration face;
  final TextDirection direction;
  final RawCornerStyle style;
  final double line;

  Path _of(Rect box) =>
      _outline(box, face, direction, style).deflate(line).path;

  // Whether a box of content with [room] round it runs past the outline.
  bool cuts(EdgeInsets room) {
    const box = Rect.fromLTWH(0, 0, 1000, 1000);
    final content = room.deflateRect(box);
    final outline = _of(box);
    return !outline.contains(content.topLeft) ||
        !outline.contains(content.topRight) ||
        !outline.contains(content.bottomLeft) ||
        !outline.contains(content.bottomRight);
  }

  @override
  Path getClip(Size size) => _of(Offset.zero & size);

  @override
  bool shouldReclip(_FlushClipper old) =>
      old.face != face ||
      old.direction != direction ||
      old.style != style ||
      old.line != line;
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
  final layered = face.presence < 1;
  final shown = face.presence.clamp(0.0, 1.0);
  // While the part comes or goes, this light and the one behind the legend
  // take turns.
  final round = face.focus.withValues(alpha: face.focus.a * shown);
  if (round.a > 0) {
    if (layered) {
      // It would shine through the part.
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(40))
          ..addPath(body.path, Offset.zero),
      );
    }
    _gapLight(
      canvas,
      rest,
      _focusColor(round, light),
      _seamLight(round, light),
      socket: seat && !recess,
    );
    if (layered) canvas.restore();
  }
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
  }
  // With no body of its own, the keyboard's light is behind its legend.
  final behind = face.focus.withValues(alpha: face.focus.a * (1 - shown));
  if (behind.a > 0) _backLight(canvas, body, _seamLight(behind, light));
  if (recess && whole) {
    // A recess glows from inside: its own light (a fault's), then the
    // keyboard's.
    if (face.recessGlow.a > 0) {
      _recessLight(canvas, body, face.recessGlow, reach: 11);
    }
    if (round.a > 0) {
      _recessLight(
        canvas,
        body,
        _focusColor(round, light),
        reach: 6,
        foot: true,
      );
    }
  }
}

// The keyboard's light where it meets the metal: the lamp's own colour at
// [focus]'s strength, in light mode as in dark mode.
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
      ..shader = RawGradient.linear(
        cut.outerRect.topCenter,
        cut.outerRect.bottomCenter,
        [Color.lerp(floor, light.colors.slot, 0.5)!, floor],
      ),
  );
}

// Light spilling from the gap round a key: the seam itself lit in [seam]
// (the theme's focus colour, which reads on the metal in light and dark mode),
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
    final lip = rest.shift(const Offset(0, 7.5)).inflate(_socketGap - 0.6);
    lip.cast(
      canvas,
      _whole,
      1.8,
      fade: (
        top: cut.top,
        foot: lip.outerRect.bottom,
        colors: [
          seam.withValues(alpha: 0),
          seam.withValues(alpha: seam.a * 0.25),
          seam,
        ],
      ),
    );
    rest
        .inflate(_socketGap + 1.4)
        .cast(
          canvas,
          _whole,
          1.2,
          fade: (
            top: cut.top,
            foot: cut.bottom,
            colors: [
              seam.withValues(alpha: 0),
              seam.withValues(alpha: seam.a * 0.1),
              seam.withValues(alpha: seam.a * 0.9),
            ],
          ),
        );
    rest
        .inflate(_socketGap)
        .draw(
          canvas,
          Paint()
            ..shader = RawGradient.linear(cut.topCenter, cut.bottomCenter, [
              color.withValues(alpha: 0),
              color.withValues(alpha: color.a * 0.12),
              color,
            ], _fadeStops),
        );
    return;
  }
  rest.inflate(2.5).cast(canvas, color.withValues(alpha: color.a * 0.5), 4.5);
  // The seam itself: faint along the top, where the part hides it, and
  // full along the foot, so the light never closes into a line round the
  // part.
  final box = rest.outerRect.inflate(2.3);
  rest
      .inflate(2.3)
      .cast(
        canvas,
        _whole,
        1.4,
        fade: (
          top: box.top,
          foot: box.bottom,
          colors: [
            seam.withValues(alpha: seam.a * 0.08),
            seam.withValues(alpha: seam.a * 0.3),
            seam.withValues(alpha: seam.a * 0.95),
          ],
        ),
      );
  // The most along the foot, where the part stands off what it is set in.
  rest.shift(const Offset(0, 5.2)).inflate(1.6).cast(canvas, seam, 1.5);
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
  canvas.save();
  body.clip(canvas);
  body.glow(
    canvas,
    foot ? _whole : color.withValues(alpha: color.a * 0.85),
    reach,
    reach * 0.55,
    // The keyboard's light comes up along the recess's foot and is faint
    // against its upper walls: light, not a frame inside the recess.
    fade: foot
        ? (
            top: box.top,
            foot: box.bottom,
            colors: [
              color.withValues(alpha: color.a * 0.1),
              color.withValues(alpha: color.a * 0.3),
              color.withValues(alpha: color.a * 0.9),
            ],
          )
        : null,
  );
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
      ..shader = RawGradient.linear(box.topCenter, box.bottomCenter, [
        color.withValues(alpha: color.a * 0.08),
        color.withValues(alpha: color.a * 0.3),
      ]),
  );
  canvas.drawRect(
    foot,
    Paint()
      ..shader = RawGradient.linear(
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

/// Draws the light of the keyboard focus round [outline], or inside of it with [inside]. Draw the surface over it. It
/// is as strong as [focus] is opaque.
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
// keys, a pane), not a slot: in dark mode its lips show.
const double _windowFrom = 28;

// How far down dark glass reflects the room in dark mode.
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
    body.inflate(1).cast(canvas, face.glow, 5);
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
            .cast(
              canvas,
              shadow.withValues(alpha: light.castStrength * 0.8 * lift),
              (0.5 + 2.5 * lift) * h,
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
      // brushed graphite cap (the lit key) catches more of it, and in dark mode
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
            .cast(
              canvas,
              shadow.withValues(alpha: light.castStrength * 0.45),
              3 * d,
            );
      }
      _fill(canvas, body, face.fill, face.fillLow);
      if (face.brushed) _brush(canvas, body, light, ratio);
      _edgeLine(canvas, body, _levelEdge(face, light), top: true, width: s);
    case StudioDepth.sunk:
      // The lower lip catches the light below the recess: in dark mode as
      // strongly as light mode's bevel, so a well stands 3:1 from the dark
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
      // Dark glass in dark mode: a shadow can't darken it, so the light shows
      // the recess. The glass reflects the room in a strip under the shadow
      // its top lip casts, clear of the first row a pane holds, and the wall
      // inside its lower lip faces the light.
      if (window && light._sheen > 0) {
        final reach = math.min(body.height * 0.6, _reflectionReach);
        body.draw(
          canvas,
          Paint()
            ..shader = RawGradient.linear(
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
              ..shader = RawGradient.linear(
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
      ..shader = RawGradient.linear(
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
      ..shader = RawLinearGradient(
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
    // Squarer in a theme with squarer keys, and in a key squarer than any of
    // Studio's own (a cap's 3): a square one has a square dish.
    final squarer = math.min((body.corner ?? 3) / 3, light._dish);
    final dish = RRect.fromRectAndRadius(
      face,
      Radius.circular(
        round
            ? face.shortestSide / 2
            : math.min(face.shortestSide / 3, height * 1.2) * squarer,
      ),
    );
    canvas.drawRRect(
      dish,
      Paint()
        ..shader = RawLinearGradient(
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
// the face is light: a light pad's crown catches the light, a dark one (the graphite main key in light mode, any dark
// pad) barely does, and keeps only its crisp top edge.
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
  final shade = shadow.withValues(alpha: light.castStrength * 0.75 * amount);
  body.glow(canvas, shade, box.shortestSide * 0.22, box.shortestSide * 0.1);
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
  paintSoftShadow(
    canvas,
    RRect.fromRectAndRadius(crown, Radius.circular(crown.height / 2)),
    color: edge.withValues(alpha: edge.a * 0.85 * amount * sheen),
    sigma: crown.height * 0.3,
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

/// Draws the light along the top edge of [outline], a pixel wide. Not exported.
void paintStudioEdgeLight(Canvas canvas, RRect outline, Color color) =>
    _edgeLine(canvas, _Outline.rrect(outline), color, top: true);

// A line [width] wide (a pixel by default) inside the top (or the bottom) edge, following the
// corners: what is outside the face moved by [width], clipped to the face, which leaves the
// crescent between them.
void _edgeLine(
  Canvas canvas,
  _Outline body,
  Color color, {
  required bool top,
  double width = 1,
}) {
  if (color.a == 0) return;
  final moved = body.shift(Offset(0, top ? width : -width));
  final paint = Paint()..color = color;
  canvas.save();
  body.clip(canvas);
  if (moved.rrect case final hole?) {
    // The sides below the corners lie on each other: between two pixels their soft
    // edges would show as a line.
    final box = body.outerRect.inflate(1);
    final reach =
        1 +
        width +
        (top
            ? math.max(hole.tlRadiusY, hole.trRadiusY)
            : math.max(hole.blRadiusY, hole.brRadiusY));
    canvas.clipRect(
      top
          ? Rect.fromLTRB(box.left, box.top, box.right, box.top + reach)
          : Rect.fromLTRB(box.left, box.bottom - reach, box.right, box.bottom),
      doAntiAlias: false,
    );
    // Not a path: a browser would make a picture of it in every frame of a scroll.
    canvas.drawDRRect(
      RawClipRRect.outlineOf(body.inflate(width + 1).rrect!),
      RawClipRRect.outlineOf(hole),
      paint,
    );
  } else {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(body.path, Offset.zero)
        ..addPath(moved.path, Offset.zero),
      paint,
    );
  }
  canvas.restore();
}

// A shadow falling inside [body] from its top edge.
void _innerShadow(
  Canvas canvas,
  _Outline body,
  Color color, {
  required double drop,
  required double blur,
}) {
  canvas.save();
  body.clip(canvas);
  paintInnerShadow(
    canvas,
    body._soft,
    color: color,
    sigma: blur,
    offset: Offset(0, drop),
    shape: body._drawnShape,
    textDirection: body.direction,
  );
  canvas.restore();
}

/// A [StudioSurface] that moves to a new [decoration] with a spring, as for a press or the focus. A change on the way
/// goes on from where it is. With Reduce Motion it is a short fade.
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

  /// A button inside a lower group, as in a segmented button.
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

  /// Whether it is a button with a narrow gap round it when it stands on a metal surface ([StudioGroundScope]).
  final bool seated;

  /// The surface to move to.
  final StudioDecoration decoration;

  /// How it moves, when [style] has no `motion`; null uses the theme's [StudioMotion.press].
  final RawMotion? motion;

  /// The styles of the component, which give the `motion`, the builders, the alignment and the cursor; null has none.
  final RawStyleOf? style;

  /// The states of the component, for [style].
  final Set<WidgetState> states;

  /// The content on the surface.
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

/// How a button looks that stays down.
extension StudioBacklight on StudioDecoration {
  /// This button as it looks when it is selected ([latched]): in light mode it has a light round its edge; in dark mode
  /// only its label is lit, and the surface stays the same.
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

/// The surfaces that Studio's components begin with.
extension StudioDecorations on StudioColors {
  /// A button.
  StudioDecoration get keyDecoration => StudioDecoration(
    fill: key,
    fillLow: keyLow,
    depth: StudioDepth.raised,
    foreground: onKey,
  );

  /// The button for the main action of a page.
  StudioDecoration get litKeyDecoration => StudioDecoration(
    fill: litKey,
    fillLow: litKeyLow,
    depth: StudioDepth.raised,
    foreground: onLitKey,
    brushed: true,
  );

  /// The button for a main action that destroys something, a little red.
  StudioDecoration get litKeyDangerDecoration => StudioDecoration(
    fill: Color.lerp(litKey, danger, 0.35)!,
    fillLow: Color.lerp(litKeyLow, danger, 0.35)!,
    depth: StudioDepth.raised,
    foreground: const Color(0xFFFFF1EE),
    brushed: true,
  );

  /// A panel.
  StudioDecoration get panelDecoration => StudioDecoration(
    fill: panel,
    fillLow: panelLow,
    depth: StudioDepth.level,
    radius: 12,
    foreground: legend,
    brushed: true,
  );

  /// A card.
  StudioDecoration get displayDecoration => StudioDecoration(
    fill: display,
    fillLow: displayLow,
    depth: StudioDepth.sunk,
    radius: 10,
    foreground: onDisplay,
  );

  /// A number display.
  StudioDecoration get readoutDecoration => StudioDecoration(
    fill: readout,
    fillLow: readoutLow,
    depth: StudioDepth.sunk,
    radius: 5,
    foreground: readoutLit,
  );

  /// A lower group for buttons, as of a segmented button.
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

/// Puts the styles of a component on a [StudioDecoration].
extension StudioStyleFace on RawStyleOf {
  /// [decoration] with the colours, corners and shadows of these styles.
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

  /// [base] with the `textStyle` of these styles.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// The colour of the edge from `side` or `sideColor`; null keeps that of the decoration. With an error the edge keeps
  /// the danger colour, unless the style gives one for the error state.
  Color? get edgeLight {
    final edge = side?.color ?? sideColor;
    if (edge == null || !states.contains(WidgetState.error)) return edge;
    final calm = RawStyleOf(layers, {...states}..remove(WidgetState.error));
    return (calm.side?.color ?? calm.sideColor) == edge ? null : edge;
  }

  /// [decoration] with the edge, corners, depth and shadows of these styles, but its own colours. It is for a component
  /// whose `backgroundColor` colours something else, as the light of a switch.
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

  /// [decoration] with only the `depth` and the `corners` of these styles.
  StudioDecoration reliefOn(StudioDecoration decoration) {
    final relief = depth;
    final corners = this.corners;
    if (relief == null && corners == null) return decoration;
    return decoration.copyWith(relief: relief, corners: corners);
  }

  /// The height of a component that is [own] high by itself, with the `minimumSize`, `maximumSize` and `fixedSize` of
  /// these styles.
  double heightOf(double own) => _held(minimumSize?.height ?? own);

  /// As [heightOf], and larger with the user's text size, so that a line of text fits. `fixedSize` and `maximumSize`
  /// still hold.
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

  /// As [box], with a least height that grows with the user's text size.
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

  /// The size limits of a component that is at least [least] by itself, with the `minimumSize`, `maximumSize` and
  /// `fixedSize` of these styles. They work as in Flutter's `ButtonStyle`.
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

  /// The limits [own] with the `minimumSize`, `maximumSize` and `fixedSize` of these styles.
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

  /// The size [own] with the `maximumSize` and `fixedSize` of these styles.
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

  /// [content] with the builders, the `alignment` and the `mouseCursor` of these styles, for [states].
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

/// A small round light that is on or off, to show a status.
///
/// ```dart
/// StudioLamp(on: recording, color: colors.danger)
/// ```
class StudioLamp extends StatefulWidget {
  /// A light, which shines when [on].
  const StudioLamp({
    super.key,
    required this.on,
    this.color,
    this.size = StudioMetrics.lampSize,
    this.style,
  });

  /// Whether it is on.
  final bool on;

  /// The colour of its light; null uses `backgroundColor` of the style, or the accent colour.
  final Color? color;

  /// Its style, over [StudioComponentThemes.lamp].
  ///
  /// Uses only `backgroundColor` for the light, `sideColor` for its ring, `minimumSize`, `maximumSize` and `fixedSize`.
  final StudioStyle? style;

  /// The diameter.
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
    // Off: unlit glass in its dimple, shaded from above. In dark mode a dark
    // dimple; in light mode pale smoked glass, so an unlit lamp never reads as a
    // dark dot beside a lit one.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RawGradient.radial(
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
    // In dark mode the dimple's bezel catches the light round the dark glass,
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
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(
          Rect.fromCircle(
            center: c,
            radius: g == 1 ? r * 1.6 : r * (1 + 0.6 * g),
          ),
          g == 1 ? r * 1.6 : r * (1 + 0.6 * g),
          g == 1 ? r * 1.6 : r * (1 + 0.6 * g),
        ),
        color: light.withValues(
          alpha: ((night ? 0.45 : 0.32) * t * g).clamp(0.0, 1.0),
        ),
        sigma: g == 1 ? r * 0.9 : r * 0.9 * g,
      );
    }
    final hot = Color.lerp(light, const Color(0xFFFFFFFF), 0.75)!;
    final deep = Color.lerp(light, const Color(0xFF000000), 0.25)!;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RawGradient.radial(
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
    // How wide a ring's band is; as wide as the lamp where it has no hole.
    final band = form.shape == StudioLampShape.ring ? r * 0.52 : r;
    final whole = switch (form.shape) {
      StudioLampShape.square => RRect.fromRectAndRadius(
        Rect.fromCircle(center: c, radius: r),
        Radius.circular(r * 0.22),
      ),
      StudioLampShape.bar => RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 2 * r, height: 0.9 * r),
        Radius.circular(r * 0.2),
      ),
      StudioLampShape.ring || StudioLampShape.round => RRect.fromRectAndRadius(
        Rect.fromCircle(center: c, radius: r),
        Radius.circular(r),
      ),
    };
    final outline = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(whole);
    if (band < r) outline.addRRect(whole.deflate(band));
    final box = outline.getBounds();
    canvas.drawPath(
      outline.shift(const Offset(0, 0.75)),
      Paint()..color = edge,
    );
    canvas.drawPath(
      outline,
      Paint()
        ..shader = RawGradient.linear(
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
      final color = light.withValues(
        alpha: ((night ? 0.45 : 0.32) * t * form.glow).clamp(0.0, 1.0),
      );
      final soft = r * 0.9 * form.glow;
      if (band < r) {
        paintSoftBorder(
          canvas,
          whole.deflate(band / 2),
          color: color,
          width: band,
          sigma: soft,
        );
      } else {
        paintSoftShadow(canvas, whole, color: color, sigma: soft);
      }
    }
    final hot = Color.lerp(light, const Color(0xFFFFFFFF), 0.75)!;
    final deep = Color.lerp(light, const Color(0xFF000000), 0.25)!;
    canvas.drawPath(
      outline,
      Paint()
        ..shader = RawGradient.radial(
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

/// A display for a number or a time. The digits have equal width, so it stays still while they change.
///
/// ```dart
/// StudioReadout('1:24:05')
/// ```
class StudioReadout extends StatelessWidget {
  /// A display with [text].
  const StudioReadout(
    this.text, {
    super.key,
    this.unit,
    this.color,
    this.style,
    this.minWidth = 0,
    this.semanticsLabel,
  });

  /// The number.
  final String text;

  /// A small unit after the number, as `%` or `dB`.
  final Widget? unit;

  /// The colour of the number; null uses `foregroundColor` of the style, or [StudioColors.readoutLit].
  final Color? color;

  /// Its style, over [StudioComponentThemes.readout]. `foregroundColor` is the colour of the numbers.
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The least width, so that the display keeps its size while the number changes.
  final double minWidth;

  /// The text for a screen reader, in place of [text].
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

/// A line across a panel, which divides its content.
///
/// ```dart
/// const StudioGroove()
/// ```
class StudioGroove extends StatelessWidget {
  /// A line that begins [indent] from the start.
  const StudioGroove({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.groove].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The space before the line.
  final double indent;

  /// The space after the line.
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ColoredBox(color: colors.groove)),
            Expanded(child: ColoredBox(color: colors.edgeLight)),
          ],
        ),
      ),
    );
  }
}

/// A small label in capitals, as above a control. Scripts without capitals stay as they are.
///
/// ```dart
/// const StudioLegend(Text('Audio quality'))
/// ```
class StudioLegend extends StatelessWidget {
  /// A label with [text].
  const StudioLegend(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.maxLines = 1,
  });

  /// The text, as "Audio quality". A plain [Text] is shown in capitals; any other widget only gets the text style.
  final Widget text;

  /// Its style, over [StudioComponentThemes.legend].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final StudioStyle? style;

  /// The colour; null uses `foregroundColor` of the style, or the theme's.
  final Color? color;

  /// How many lines it has at most, with an ellipsis after them; null sets no limit.
  final int? maxLines;

  /// Whether the script of [text] has capitals.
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
