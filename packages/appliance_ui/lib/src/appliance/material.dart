/// The surfaces of Appliance, for widgets of your own that should look as its
/// components: [ApplianceSurface] with an [ApplianceSurfaceDecoration],
/// [ApplianceHousing] for a page's background and [ApplianceLamp] for a small
/// light.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/backlight.dart';
import 'finish.dart';
import 'merge.dart';
import 'shared/corners.dart';
import 'theme.dart';

const Color _clear = Color(0x00000000);

/// How a surface looks: its colours from [top] to [bottom], how high or low it
/// is ([lift]), how far it is pressed ([travel]), its corners and its light
/// when it has the keyboard focus. Two of them can be mixed with [lerp], which
/// is how a button goes down.
///
/// Use the constructors for the usual surfaces:
/// [ApplianceSurfaceDecoration.key], [ApplianceSurfaceDecoration.keyDown],
/// [ApplianceSurfaceDecoration.well] and [ApplianceSurfaceDecoration.plate].
@immutable
class ApplianceSurfaceDecoration with Diagnosticable {
  /// A surface from [top] to [bottom].
  const ApplianceSurfaceDecoration({
    required this.top,
    required this.bottom,
    this.lift = 0,
    this.seam = 0,
    this.travel = 0,
    this.radius = BorderRadius.zero,
    this.corners,
    this.borderRadius,
    this.circle = false,
    this.foreground = _clear,
    this.focus = _clear,
    @Deprecated(
      'Focus lights no plate round a part: a printed part lights a lamp '
      'beside it. This has no effect.',
    )
    this.focusReach = 0,
    this.edge = _clear,
    this.edgeWidth = 1.5,
    this.borderWidth,
    this.shape,
    this.shadows,
  }) : _passes = false;

  // [d] on its way from a raised surface to a sunken one or back.
  ApplianceSurfaceDecoration._passing(ApplianceSurfaceDecoration d)
    : top = d.top,
      bottom = d.bottom,
      lift = d.lift,
      seam = d.seam,
      travel = d.travel,
      radius = d.radius,
      corners = d.corners,
      borderRadius = d.borderRadius,
      circle = d.circle,
      foreground = d.foreground,
      focus = d.focus,
      focusReach = d.focusReach,
      edge = d.edge,
      edgeWidth = d.edgeWidth,
      borderWidth = d.borderWidth,
      shape = d.shape,
      shadows = d.shadows,
      _passes = true;

  /// The surface of a button in [colors].
  factory ApplianceSurfaceDecoration.key(
    ApplianceColors colors, {
    double radius = 10,
    bool circle = false,
  }) => ApplianceSurfaceDecoration(
    top: colors.keyTop,
    bottom: colors.keyBottom,
    lift: 1,
    radius: BorderRadius.circular(radius),
    circle: circle,
    foreground: colors.text,
  );

  /// The surface of a button that is pressed or stays down.
  factory ApplianceSurfaceDecoration.keyDown(
    ApplianceColors colors, {
    double radius = 10,
    bool circle = false,
  }) => ApplianceSurfaceDecoration(
    top: colors.keyDownTop,
    bottom: colors.keyDownBottom,
    lift: -0.7,
    travel: 1,
    radius: BorderRadius.circular(radius),
    circle: circle,
    foreground: colors.text,
  );

  /// A surface lower than the panel, as of a text field or a display.
  factory ApplianceSurfaceDecoration.well(
    ApplianceColors colors, {
    double radius = 10,
    Color? fill,
  }) => ApplianceSurfaceDecoration(
    top: fill ?? colors.well,
    bottom: fill ?? colors.well,
    lift: -1,
    radius: BorderRadius.circular(radius),
    foreground: colors.text,
  );

  /// The surface of a panel.
  factory ApplianceSurfaceDecoration.plate(
    ApplianceColors colors, {
    double radius = 14,
  }) => ApplianceSurfaceDecoration(
    top: colors.surface,
    bottom: colors.surface,
    seam: 1,
    radius: BorderRadius.circular(radius),
    foreground: colors.text,
  );

  /// The colour at the top.
  final Color top;

  /// The colour at the bottom.
  final Color bottom;

  /// How high it is: 1 for higher, as a button, 0 for level and -1 for lower,
  /// as a text field.
  final double lift;

  /// How much of the line round a panel shows, from 0 to 1.
  final double seam;

  /// How far it is pressed, from 0 to 1 of [ApplianceMoulding.travel].
  final double travel;

  /// The corners, as [ApplianceThemeData.radiusKey]. [borderRadius] and
  /// [corners] come before it.
  final BorderRadius radius;

  /// The corners as steps of the theme's [ApplianceThemeData.shapeScheme]; one
  /// that is null keeps that of [radius]. Null uses [radius] for all.
  final RawCorners? corners;

  /// The corners as radii, which come before [corners] and [radius].
  /// `double.infinity` makes a round end. Has no effect on a [circle].
  final BorderRadiusGeometry? borderRadius;

  /// Whether it is a circle, as a radio button.
  final bool circle;

  /// The colour of the text and icons on it.
  final Color foreground;

  /// The colour of the light for the keyboard focus; transparent without it.
  final Color focus;

  /// Has no effect. A component without a surface, as a link, shows a small
  /// light beside it when it has the focus.
  @Deprecated(
    'Focus lights no plate round a part: a printed part lights a lamp '
    'beside it. This has no effect.',
  )
  final double focusReach;

  // Whether it is between raised and sunken, so that it is flat only for a
  // moment and isn't a printed part with a lamp for the focus.
  final bool _passes;

  ApplianceSurfaceDecoration _passingIf(bool passes) =>
      passes ? ApplianceSurfaceDecoration._passing(this) : this;

  /// The colour of a border, as for an error; transparent for none.
  final Color edge;

  /// The width of the border in [edge]; 1.5 by default.
  final double edgeWidth;

  /// The width of the line round a disabled component with a border of its own;
  /// null uses the usual one.
  final double? borderWidth;

  /// A shape of your own, as a [BeveledRectangleBorder], which comes before the
  /// corners. Has no effect on a [circle]. Null uses the corners.
  final OutlinedBorder? shape;

  /// Shadows in place of the usual one of a raised surface; null keeps that.
  final List<BoxShadow>? shadows;

  /// This surface for a disabled component: level with the panel, and with
  /// [ApplianceColors.textDisabled].
  ApplianceSurfaceDecoration asDisabled(ApplianceColors colors) {
    final mid = Color.lerp(colors.keyTop, colors.keyBottom, .5)!;
    final matte = mid.computeLuminance() < colors.surface.computeLuminance()
        ? mid
        : colors.surface;
    return copyWith(
      top: matte,
      bottom: matte,
      lift: 0,
      seam: .6,
      travel: 0,
      foreground: colors.textDisabled,
    );
  }

  /// A copy with the given values replaced.
  ApplianceSurfaceDecoration copyWith({
    Color? top,
    Color? bottom,
    double? lift,
    double? seam,
    double? travel,
    BorderRadius? radius,
    RawCorners? corners,
    BorderRadiusGeometry? borderRadius,
    bool? circle,
    Color? foreground,
    Color? focus,
    @Deprecated(
      'Focus lights no plate round a part: a printed part lights a lamp '
      'beside it. This has no effect.',
    )
    double? focusReach,
    Color? edge,
    double? edgeWidth,
    double? borderWidth,
    OutlinedBorder? shape,
    List<BoxShadow>? shadows,
  }) => ApplianceSurfaceDecoration(
    top: top ?? this.top,
    bottom: bottom ?? this.bottom,
    lift: lift ?? this.lift,
    seam: seam ?? this.seam,
    travel: travel ?? this.travel,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    borderRadius: borderRadius ?? this.borderRadius,
    circle: circle ?? this.circle,
    foreground: foreground ?? this.foreground,
    focus: focus ?? this.focus,
    focusReach: focusReach ?? this.focusReach,
    edge: edge ?? this.edge,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    borderWidth: borderWidth ?? this.borderWidth,
    shape: shape ?? this.shape,
    shadows: shadows ?? this.shadows,
  )._passingIf(_passes);

  // Its corners as radii, for a lerp that moves them one by one.
  BorderRadiusGeometry get _radii => borderRadius ?? radius;

  // A full round end (`double.infinity`) as a radius past any part's half,
  // so a corner eases to and from it instead of failing the lerp.
  static BorderRadiusGeometry _finite(BorderRadiusGeometry r) {
    Radius f(Radius c) =>
        Radius.elliptical(math.min(c.x, _roundEnd), math.min(c.y, _roundEnd));
    return switch (r) {
      BorderRadius() => BorderRadius.only(
        topLeft: f(r.topLeft),
        topRight: f(r.topRight),
        bottomLeft: f(r.bottomLeft),
        bottomRight: f(r.bottomRight),
      ),
      BorderRadiusDirectional() => BorderRadiusDirectional.only(
        topStart: f(r.topStart),
        topEnd: f(r.topEnd),
        bottomStart: f(r.bottomStart),
        bottomEnd: f(r.bottomEnd),
      ),
      _ => r,
    };
  }

  static const double _roundEnd = 1000;

  /// This surface with its [corners] as radii, from
  /// [ApplianceThemeData.shapeScheme]. [ApplianceSurface] does this by itself.
  ApplianceSurfaceDecoration resolveCorners(
    ApplianceThemeData theme, [
    TextDirection direction = TextDirection.ltr,
  ]) {
    final asked = corners;
    if (asked == null) return this;
    if (borderRadius != null) return _withCorners(borderRadius);
    final held = asked;
    final scale = theme.shapeScheme.corners;
    final ltr = direction == TextDirection.ltr;
    Radius at(RawCorner? step, Radius own) => switch (step) {
      null => own,
      RawCorner.none => Radius.zero,
      RawCorner.extraSmall => Radius.circular(scale.extraSmall),
      RawCorner.small => Radius.circular(scale.small),
      RawCorner.medium => Radius.circular(scale.medium),
      RawCorner.large => Radius.circular(scale.large),
      RawCorner.extraLarge => Radius.circular(scale.extraLarge),
      RawCorner.full => Radius.circular(scale.fullMaxRadius ?? double.infinity),
    };
    return _withCorners(
      BorderRadiusDirectional.only(
        topStart: at(held.topStart, ltr ? radius.topLeft : radius.topRight),
        topEnd: at(held.topEnd, ltr ? radius.topRight : radius.topLeft),
        bottomStart: at(
          held.bottomStart,
          ltr ? radius.bottomLeft : radius.bottomRight,
        ),
        bottomEnd: at(
          held.bottomEnd,
          ltr ? radius.bottomRight : radius.bottomLeft,
        ),
      ),
    );
  }

  ApplianceSurfaceDecoration _withCorners(BorderRadiusGeometry? radii) =>
      ApplianceSurfaceDecoration(
        top: top,
        bottom: bottom,
        lift: lift,
        seam: seam,
        travel: travel,
        radius: radius,
        borderRadius: radii,
        circle: circle,
        foreground: foreground,
        focus: focus,
        focusReach: focusReach,
        edge: edge,
        edgeWidth: edgeWidth,
        borderWidth: borderWidth,
        shape: shape,
        shadows: shadows,
      )._passingIf(_passes);

  // The step between [a] and [b] at [t]. A colour that comes from nothing or
  // goes is the same colour all the way, whatever a clear one is made of.
  static Color _fade(Color a, Color b, double t) => Color.lerp(
    a.a == 0 ? b.withValues(alpha: 0) : a,
    b.a == 0 ? a.withValues(alpha: 0) : b,
    t,
  )!;

  /// The step between [a] and [b] at [t].
  static ApplianceSurfaceDecoration lerp(
    ApplianceSurfaceDecoration a,
    ApplianceSurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double at(double x, double y) => x + (y - x) * t;
    return ApplianceSurfaceDecoration(
      top: _fade(a.top, b.top, t),
      bottom: _fade(a.bottom, b.bottom, t),
      lift: at(a.lift, b.lift),
      seam: at(a.seam, b.seam),
      travel: at(a.travel, b.travel),
      radius: BorderRadius.lerp(a.radius, b.radius, t)!,
      corners: t < 0.5 ? a.corners : b.corners,
      borderRadius: a.borderRadius == null && b.borderRadius == null
          ? null
          : BorderRadiusGeometry.lerp(_finite(a._radii), _finite(b._radii), t),
      circle: t < 0.5 ? a.circle : b.circle,
      foreground: _fade(a.foreground, b.foreground, t),
      focus: _fade(a.focus, b.focus, t),
      focusReach: at(a.focusReach, b.focusReach),
      edge: _fade(a.edge, b.edge, t),
      edgeWidth: at(a.edgeWidth, b.edgeWidth),
      borderWidth: a.borderWidth == null && b.borderWidth == null
          ? null
          : at(a.borderWidth ?? 1, b.borderWidth ?? 1),
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : ShapeBorder.lerp(a.shape, b.shape, t) as OutlinedBorder?,
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
    )._passingIf(a._passes || a.lift * b.lift < 0);
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceSurfaceDecoration &&
      other.top == top &&
      other.bottom == bottom &&
      other.lift == lift &&
      other._passes == _passes &&
      other.seam == seam &&
      other.travel == travel &&
      other.radius == radius &&
      other.corners == corners &&
      other.borderRadius == borderRadius &&
      other.circle == circle &&
      other.foreground == foreground &&
      other.focus == focus &&
      other.focusReach == focusReach &&
      other.edge == edge &&
      other.edgeWidth == edgeWidth &&
      other.borderWidth == borderWidth &&
      other.shape == shape &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    top,
    bottom,
    lift,
    seam,
    travel,
    radius,
    corners,
    borderRadius,
    circle,
    foreground,
    focus,
    focusReach,
    edge,
    edgeWidth,
    borderWidth,
    shape,
    shadows == null ? null : Object.hashAll(shadows!),
    _passes,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('top', top))
      ..add(ColorProperty('bottom', bottom))
      ..add(DoubleProperty('lift', lift))
      ..add(DoubleProperty('seam', seam, defaultValue: 0))
      ..add(DoubleProperty('travel', travel, defaultValue: 0))
      ..add(ColorProperty('focus', focus, defaultValue: _clear))
      ..add(DoubleProperty('focusReach', focusReach, defaultValue: 0))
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
      ..add(DoubleProperty('edgeWidth', edgeWidth, defaultValue: 1.5))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }
}

/// What a component stands on. On a panel a button stands in a recess and has
/// no shadow; on the page's background it has one.
enum ApplianceGround {
  /// The page's background, which is the default.
  housing,

  /// A panel, a dialog or a sheet.
  panel,

  /// A lower surface, as a text field, a display or the background of a group
  /// of buttons.
  well,
}

/// Tells the components in it what they stand on. Panels, dialogs, sheets and
/// lower surfaces of Appliance do it by themselves; use it for a surface of
/// your own.
///
/// Whether a button on a panel stands in a recess can be set with
/// [ApplianceMerge].
///
/// ```dart
/// ApplianceGroundScope(ground: ApplianceGround.panel, child: ApplianceButton(onPressed: () {}, child: const Text('Start')))
/// ```
class ApplianceGroundScope extends InheritedWidget {
  /// Says that [child] stands on [ground].
  const ApplianceGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What [child] stands on.
  final ApplianceGround ground;

  /// The scope above [context]; null when there is none, on the page's
  /// background.
  ///
  /// ```dart
  /// final onPanel = ApplianceGroundScope.maybeOf(context)?.ground == ApplianceGround.panel;
  /// ```
  static ApplianceGroundScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ApplianceGroundScope>();

  /// What [context] stands on: [ApplianceGround.housing] without a scope.
  static ApplianceGround of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ApplianceGroundScope>()
          ?.ground ??
      ApplianceGround.housing;

  @override
  bool updateShouldNotify(ApplianceGroundScope oldWidget) =>
      oldWidget.ground != ground;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ApplianceGround>('ground', ground));
  }
}

/// A surface with [decoration], as that of a button or a panel, for a widget of
/// your own. The content goes down with a press.
///
/// ```dart
/// ApplianceSurface(decoration: ApplianceSurfaceDecoration.key(colors), child: const Text('Start'))
/// ```
class ApplianceSurface extends StatelessWidget {
  /// [child] on a surface with [decoration].
  const ApplianceSurface({
    super.key,
    required this.decoration,
    this.child,
    this.merge,
  });

  /// How the surface looks.
  final ApplianceSurfaceDecoration decoration;

  /// The content.
  final Widget? child;

  /// Whether a raised surface on a panel stands in a recess. Null uses the
  /// nearest [ApplianceMergeScope], and then [ApplianceThemeData.merges].
  ///
  /// ```dart
  /// ApplianceSurface(decoration: ApplianceSurfaceDecoration.key(colors), merge: ApplianceMerge.separate)
  /// ```
  final ApplianceMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    var face = applianceCornerStyled(
      decoration.resolveCorners(theme, direction),
      theme,
    );
    final ground = ApplianceGroundScope.of(context);
    // On a panel a key sits in a recess moulded into it, up or pressed: the
    // recess's walls round it, no shade of its own on the panel. An app's
    // own shadows are kept.
    final seated =
        (face.lift > 0 || face.travel > 0) &&
        face.shadows == null &&
        !face.circle &&
        ground == ApplianceGround.panel &&
        ApplianceMerge.resolve(context, own: merge, kind: ApplianceSurface) ==
            ApplianceMerge.merge;
    if (seated && face.lift > 0) {
      face = face.copyWith(shadows: const <BoxShadow>[]);
    }
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final painted = CustomPaint(
      painter: _FacePainter(
        face,
        theme.colors,
        contrast,
        direction,
        theme.moulding,
      ),
      child: child == null
          ? null
          : Transform.translate(
              offset: Offset(
                0,
                face.travel * ApplianceTheme.of(context).moulding.travel,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: face.foreground),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: face.foreground),
                  // What stands in a sunken part rests on its floor; on any
                  // other it stands on what the part does. In the same boxes
                  // either way, so it keeps its state as the part moves.
                  child: ApplianceGroundScope(
                    ground: face.lift < 0 ? ApplianceGround.well : ground,
                    child: child!,
                  ),
                ),
              ),
            ),
    );
    return CustomPaint(
      painter: seated
          ? _SocketPainter(face, theme.colors, direction, theme.moulding.light)
          : null,
      child: painted,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ApplianceSurfaceDecoration>(
          'decoration',
          decoration,
        ),
      )
      ..add(EnumProperty<ApplianceMerge>('merge', merge, defaultValue: null));
  }
}

// The recess a key on a panel sits in: its walls just round the key, the
// top one in the panel's shade and the bottom one catching the light.
class _SocketPainter extends CustomPainter {
  _SocketPainter(this.face, this.colors, this.direction, this.light);

  final ApplianceSurfaceDecoration face;
  final ApplianceColors colors;
  final TextDirection direction;
  final double light;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final own = face.borderRadius;
    final key = own != null
        ? applianceCornerRect(rect, own, direction)
        : face.radius.toRRect(rect);
    final wall = RawCornerBorder.outsetRRect(key, _socketWall);
    final night = colors.brightness == Brightness.dark;
    final paint = Paint()
      ..shader = RawLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colors.shade.withValues(alpha: (night ? 0.55 : 0.2) * light),
          colors.shade.withValues(alpha: (night ? 0.3 : 0.08) * light),
          colors.seamLight.withValues(alpha: colors.seamLight.a * light),
        ],
        stops: const [0, 0.6, 1],
      ).createShader(wall.outerRect);
    final shape = face.shape;
    if (shape == null) {
      canvas.drawDRRect(wall, RawClipRRect.outlineOf(key), paint);
      return;
    }
    // A key along a border of its own: the wall between that and the border the
    // wall's width outside it.
    final outside = RawCornerBorder.maybeFrom(shape)
        ?.outset(const EdgeInsets.all(_socketWall));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(
          (outside ?? shape).getOuterPath(
            wall.outerRect,
            textDirection: direction,
          ),
          Offset.zero,
        )
        ..addPath(
          shape.getOuterPath(rect, textDirection: direction),
          Offset.zero,
        ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SocketPainter old) =>
      old.face != face ||
      old.colors != colors ||
      old.direction != direction ||
      old.light != light;
}

// How far a key's recess shows round it.
const double _socketWall = 2;

class _FacePainter extends CustomPainter {
  _FacePainter(
    this.face,
    this.colors,
    this.contrast,
    this.direction,
    this.moulding,
  );

  final ApplianceSurfaceDecoration face;
  final ApplianceColors colors;
  final bool contrast;
  final TextDirection direction;
  final ApplianceMoulding moulding;

  @override
  void paint(Canvas canvas, Size size) {
    paintApplianceSurface(
      canvas,
      Offset.zero & size,
      face,
      colors,
      contrast,
      direction,
      moulding,
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.face != face ||
      old.colors != colors ||
      old.contrast != contrast ||
      old.direction != direction ||
      old.moulding != moulding;
}

/// The blur of the shadow right below a button. Flutter draws a smaller one
/// much slower.
const double _crisp = 0.51;

/// Draws [decoration] in [rect], as [ApplianceSurface] does, for a widget that
/// paints by itself. With high [contrast] the edges are darker. [moulding] sets
/// how strong light and shadow are.
void paintApplianceSurface(
  Canvas canvas,
  Rect rect,
  ApplianceSurfaceDecoration decoration,
  ApplianceColors colors, [
  bool contrast = false,
  TextDirection textDirection = TextDirection.ltr,
  ApplianceMoulding moulding = ApplianceMoulding.standard,
]) {
  if (decoration.shape case final shape? when !decoration.circle) {
    return _paintShapedFace(
      canvas,
      shape,
      rect,
      decoration,
      colors,
      contrast,
      moulding,
      textDirection,
    );
  }
  final own = decoration.borderRadius;
  final r = decoration.circle
      ? RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2))
      : own != null
      ? applianceCornerRect(rect, own, textDirection)
      : decoration.radius.toRRect(rect);
  final night = colors.brightness == Brightness.dark;
  final shade = colors.shade;
  final raised = math.max(decoration.lift, 0.0) * moulding.light;
  final sunk = math.max(-decoration.lift, 0.0) * moulding.light;

  // A faceplate's parting line: a shaded groove round it and a lit lip
  // under the groove.
  if (decoration.seam > 0) {
    final groove = RawCornerBorder.outsetRRect(r, 1.5);
    canvas.drawDRRect(
      groove.shift(const Offset(0, 1)),
      RawClipRRect.outlineOf(groove),
      Paint()..color = _scaled(colors.seamLight, decoration.seam),
    );
    canvas.drawDRRect(
      groove,
      RawClipRRect.outlineOf(r),
      Paint()
        ..color = _scaled(
          contrast ? colors.textMuted : colors.seamShade,
          decoration.seam,
        ),
    );
  }

  // A raised part's shade on the panel under it, or the app's shadows.
  if (decoration.shadows case final shadows?) {
    for (final s in shadows) {
      _paintGiven(canvas, RawCornerBorder.outsetRRect(r, s.spreadRadius), s);
    }
  } else if (raised > 0) {
    _paintRaisedShade(canvas, r, shade, raised, night: night);
  }

  // Focused, a raised key's lamp light leaks softly from under it onto the
  // housing, warm along its foot; the key covers the rest. A window (a
  // field, a display, a well) lights its backlight; a printed part (a text
  // key, a link, a crumb, a row, a cell) lights a lamp beside it. No line is
  // drawn round any of them.
  // The lamp's own light, warmed through the plastic, in light and dark mode.
  final focusLight = decoration.focus.a <= 0
      ? null
      : applianceFocusLight(
          decoration.focus,
          decoration.top,
          bottom: decoration.bottom,
          color: decoration.foreground,
        );
  final forms = _focusForms(decoration, moulding);
  if (focusLight != null && forms.leak > 0) {
    paintApplianceLeak(canvas, r, _weaker(focusLight, forms.leak));
  }

  // A sunken part's lit lip, just under its bottom edge.
  if (sunk > 0) {
    canvas.drawDRRect(
      RawCornerBorder.outsetRRect(r.shift(const Offset(0, 1)), 0.5),
      RawClipRRect.outlineOf(RawCornerBorder.outsetRRect(r, 0.5)),
      Paint()..color = _scaled(colors.seamLight, sunk),
    );
  }

  // The panel's edge shades the top of a well.
  final wall = shade.withValues(
    alpha: ((night ? 0.6 : 0.22) * sunk).clamp(0.0, 1.0),
  );
  // The plastic.
  canvas.drawRRect(
    r,
    Paint()
      ..shader = decoration.top == decoration.bottom
          ? null
          : RawGradient.linear(rect.topCenter, rect.bottomCenter, [
              decoration.top,
              decoration.bottom,
            ])
      ..color = decoration.top,
  );

  canvas
    ..save()
    ..clipRRect(RawClipRRect.outlineOf(r));
  if (raised > 0) {
    // The light on the top edge, the shade on the bottom one.
    canvas
      ..drawDRRect(
        r,
        RawClipRRect.outlineOf(r.shift(const Offset(0, 1))),
        Paint()..color = _scaled(colors.highlight, raised),
      )
      ..drawDRRect(
        r,
        RawClipRRect.outlineOf(r.shift(const Offset(0, -1))),
        Paint()..color = shade.withValues(alpha: (night ? 0.2 : 0.08) * raised),
      );
  }
  if (sunk > 0) {
    paintInnerShadow(
      canvas,
      r,
      color: wall,
      sigma: 1.2,
      offset: const Offset(0, 1.2),
    );
  }
  if (decoration.seam > 0) {
    // A faceplate's moulded top edge catches the light.
    canvas.drawDRRect(
      r,
      RawClipRRect.outlineOf(r.shift(const Offset(0, 1))),
      Paint()
        ..color = _scaled(
          colors.highlight,
          decoration.seam * (night ? 0.5 : 0.75),
        ),
    );
  }
  canvas.restore();

  // The rim: a fine edge round a raised or sunken part, so plastic on
  // plastic still has an outline.
  final rim = _rimInk(decoration, colors, contrast, raised, sunk);
  if (rim != null) {
    final width = decoration.borderWidth ?? 1;
    final outline = decoration.borderWidth != null || sunk > raised
        ? r.deflate(width / 2)
        : RawCornerBorder.outsetRRect(r, 0.5);
    canvas.drawRRect(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = rim,
    );
  }
  final edged = decoration.edge.a > 0 && decoration.edgeWidth > 0;
  if (edged) {
    canvas.drawRRect(
      r.deflate(decoration.edgeWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = decoration.edgeWidth
        ..color = decoration.edge,
    );
  }

  if (focusLight != null && forms.window > 0) {
    final (light, wash) = _windowLight(
      decoration,
      r.outerRect,
      colors,
      focusLight,
    );
    paintApplianceBacklight(
      canvas,
      r,
      _weaker(light, forms.window),
      wash: wash,
    );
  }
  if (focusLight != null && forms.lamp > 0) {
    // A pilot lamp lit in the theme's lamp colour.
    paintApplianceFocusLamp(
      canvas,
      applianceFocusLampAt(r.outerRect, textDirection),
      colors.signal.withValues(alpha: decoration.focus.a * forms.lamp),
    );
  }
}

// [box]'s shade on the panel under it, as a part [raised] so far casts it.
void _paintRaisedShade(
  Canvas canvas,
  RRect box,
  Color shade,
  double raised, {
  required bool night,
  ShapeBorder? shape,
  TextDirection? textDirection,
}) {
  for (final (drop, sigma, strength) in [
    (1.5, 1.5, night ? 0.3 : 0.12),
    (1.0, _crisp, night ? 0.35 : 0.16),
  ]) {
    paintSoftShadow(
      canvas,
      box,
      color: shade.withValues(alpha: strength * raised),
      sigma: sigma,
      offset: Offset(0, drop),
      shape: shape,
      textDirection: textDirection,
    );
  }
}

// [box]'s shadow as an app gave it.
void _paintGiven(
  Canvas canvas,
  RRect box,
  BoxShadow shadow, {
  ShapeBorder? shape,
  TextDirection? textDirection,
}) {
  if (shadow.blurStyle == BlurStyle.normal) {
    paintSoftShadow(
      canvas,
      box,
      color: shadow.color,
      sigma: shadow.blurSigma,
      offset: shadow.offset,
      shape: shape,
      textDirection: textDirection,
    );
  } else {
    canvas.drawPath(
      shape?.getOuterPath(
            box.outerRect.shift(shadow.offset),
            textDirection: textDirection,
          ) ??
          (Path()..addRRect(box.shift(shadow.offset))),
      shadow.toPaint(),
    );
  }
}

// [paintApplianceSurface] along [outline], an app's own border: the same
// plastic, light, shade, parting line, rim, edge and focus light, each laid
// along the border's path.
void _paintShapedFace(
  Canvas canvas,
  ShapeBorder shape,
  Rect rect,
  ApplianceSurfaceDecoration decoration,
  ApplianceColors colors,
  bool contrast,
  ApplianceMoulding moulding,
  TextDirection textDirection,
) {
  final outline = shape.getOuterPath(rect, textDirection: textDirection);
  final box = RRect.fromRectXY(rect, 0, 0);
  final night = colors.brightness == Brightness.dark;
  final shade = colors.shade;
  final raised = math.max(decoration.lift, 0.0) * moulding.light;
  final sunk = math.max(-decoration.lift, 0.0) * moulding.light;
  Path shifted(double dy) => outline.shift(Offset(0, dy));
  // What lies in one of [a] and [b] and not both, filled even-odd: inside
  // the outline's clip, [a] less [b] (no path combining, which a browser
  // fills solid).
  Path minus(Path a, Path b) => Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(a, Offset.zero)
    ..addPath(b, Offset.zero);
  Paint stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  if (decoration.seam > 0) {
    canvas
      ..drawPath(outline, stroke(_scaled(colors.seamLight, decoration.seam), 3))
      ..drawPath(
        outline,
        stroke(
          _scaled(
            contrast ? colors.textMuted : colors.seamShade,
            decoration.seam,
          ),
          1.5,
        ),
      );
  }
  if (decoration.shadows case final shadows?) {
    for (final s in shadows) {
      _paintGiven(canvas, box, s, shape: shape, textDirection: textDirection);
    }
  } else if (raised > 0) {
    _paintRaisedShade(
      canvas,
      box,
      shade,
      raised,
      night: night,
      shape: shape,
      textDirection: textDirection,
    );
  }
  // Focused, a raised key's light leaks softly from under it onto the
  // housing, as on a rounded face.
  // The lamp's own light, warmed through the plastic, in light and dark mode.
  final focusLight = decoration.focus.a <= 0
      ? null
      : applianceFocusLight(
          decoration.focus,
          decoration.top,
          bottom: decoration.bottom,
          color: decoration.foreground,
        );
  final forms = _focusForms(decoration, moulding);
  if (focusLight != null && forms.leak > 0) {
    paintApplianceLeakShape(
      canvas,
      shape,
      rect,
      _weaker(focusLight, forms.leak),
      textDirection,
    );
  }
  if (sunk > 0) {
    canvas.drawPath(
      shifted(1),
      Paint()..color = _scaled(colors.seamLight, sunk),
    );
  }
  canvas.drawPath(
    outline,
    Paint()
      ..shader = decoration.top == decoration.bottom
          ? null
          : RawGradient.linear(rect.topCenter, rect.bottomCenter, [
              decoration.top,
              decoration.bottom,
            ])
      ..color = decoration.top,
  );
  canvas
    ..save()
    ..clipPath(outline);
  if (raised > 0) {
    canvas
      ..drawPath(
        minus(outline, shifted(1)),
        Paint()..color = _scaled(colors.highlight, raised),
      )
      ..drawPath(
        minus(outline, shifted(-1)),
        Paint()..color = shade.withValues(alpha: (night ? 0.2 : 0.08) * raised),
      );
  }
  if (sunk > 0) {
    paintInnerShadow(
      canvas,
      box,
      color: shade.withValues(alpha: (night ? 0.6 : 0.22) * sunk),
      sigma: 1.2,
      offset: const Offset(0, 1.2),
      shape: shape,
      textDirection: textDirection,
    );
  }
  if (decoration.seam > 0) {
    canvas.drawPath(
      minus(outline, shifted(1)),
      Paint()
        ..color = _scaled(
          colors.highlight,
          decoration.seam * (night ? 0.5 : 0.75),
        ),
    );
  }
  canvas.restore();
  final rim = _rimInk(decoration, colors, contrast, raised, sunk);
  if (rim != null) {
    final width = decoration.borderWidth;
    if (width == null) {
      canvas.drawPath(outline, stroke(rim, 1));
    } else {
      canvas
        ..save()
        ..clipPath(outline)
        ..drawPath(outline, stroke(rim, width * 2))
        ..restore();
    }
  }
  final edged = decoration.edge.a > 0 && decoration.edgeWidth > 0;
  if (edged) {
    // Inside the outline, as a rounded face's edge is.
    canvas
      ..save()
      ..clipPath(outline)
      ..drawPath(outline, stroke(decoration.edge, decoration.edgeWidth * 2))
      ..restore();
  }
  // Focused, a window lights its backlight and a printed part a lamp beside
  // it, as on a rounded face.
  if (focusLight != null && forms.window > 0) {
    final (light, wash) = _windowLight(decoration, rect, colors, focusLight);
    paintApplianceBacklightPath(
      canvas,
      outline,
      rect,
      _weaker(light, forms.window),
      wash: wash,
    );
  }
  if (focusLight != null && forms.lamp > 0) {
    paintApplianceFocusLamp(
      canvas,
      applianceFocusLampAt(rect, textDirection),
      colors.signal.withValues(alpha: decoration.focus.a * forms.lamp),
    );
  }
}

/// [decoration] with the shape of the corners in [theme], as bevelled ones;
/// round ones change nothing. A circle, or a surface with a
/// [ApplianceSurfaceDecoration.shape], stays as it is.
ApplianceSurfaceDecoration applianceCornerStyled(
  ApplianceSurfaceDecoration decoration,
  ApplianceThemeData theme,
) {
  final style = theme.shapeScheme.corners.style;
  if (style == RawCornerStyle.round ||
      decoration.circle ||
      decoration.shape != null) {
    return decoration;
  }
  return decoration.copyWith(
    shape: RawCornerBorder(
      style: style,
      borderRadius: decoration.borderRadius ?? decoration.radius,
    ),
  );
}

// How strong each form of the focus light is on [decoration]: [leak] from under
// a raised key, [window] inside a sunken surface, and [lamp] for a printed
// part. On the way from one to the other the first gets weaker before the next
// comes. A key that goes down is flat only for a moment and has no lamp there,
// and a printed part whose spring goes a little too far up keeps its own.
({double leak, double window, double lamp}) _focusForms(
  ApplianceSurfaceDecoration decoration,
  ApplianceMoulding moulding,
) {
  final lift = decoration.lift;
  final hasKeys = moulding.light > 0;
  final passes = decoration._passes && hasKeys;
  if (lift > 0 && hasKeys) {
    return (
      leak: ((lift - 0.2) / 0.4).clamp(0.0, 1.0),
      window: 0,
      lamp: passes ? 0 : (1 - lift / 0.2).clamp(0.0, 1.0),
    );
  }
  if (passes) {
    return (leak: 0, window: (-lift / 0.4).clamp(0.0, 1.0), lamp: 0);
  }
  return lift < -0.4
      ? (leak: 0, window: 1, lamp: 0)
      : (leak: 0, window: 0, lamp: 1);
}

Color _weaker(Color color, double by) =>
    by == 1 ? color : color.withValues(alpha: color.a * by);

/// The colour of the light for the keyboard focus on a surface from [fill] to
/// [bottom]; it is lighter on a light surface or with a light text [color].
Color applianceFocusLight(
  Color focus,
  Color fill, {
  Color? bottom,
  Color? color,
}) {
  final face = Color.lerp(fill, bottom ?? fill, 0.5)!;
  final bright = color != null && color.computeLuminance() > 0.8;
  final warmth = face.computeLuminance() > 0.45 || bright ? 0.4 : 0.22;
  return Color.lerp(
    focus,
    const Color(0xFFFFE8BD),
    warmth,
  )!.withValues(alpha: focus.a);
}

// The light in a focused window over [rect], and how much of it lies over the
// whole glass: [warmed], or in light mode, in a window as small as a checked box
// or a chosen chip, more of the lamp's own deep colour, as the warmed light is
// lost on so little light plastic.
(Color, double) _windowLight(
  ApplianceSurfaceDecoration decoration,
  Rect rect,
  ApplianceColors colors,
  Color warmed,
) => colors.brightness == Brightness.light && rect.shortestSide < 40
    ? (Color.lerp(decoration.focus, warmed, 0.45)!, applianceBacklightWash * 2)
    : (warmed, applianceBacklightWash);

// The native relief or, on a level disabled face, the key's parting-line ink.
Color? _rimInk(
  ApplianceSurfaceDecoration decoration,
  ApplianceColors colors,
  bool contrast,
  double raised,
  double sunk,
) {
  if (decoration.borderWidth == 0) return null;
  final night = colors.brightness == Brightness.dark;
  final alpha = raised * (night ? 0.5 : 0.26) + sunk * (night ? 0.4 : 0.24);
  if (alpha > 0) {
    return contrast
        ? colors.textMuted
        : colors.shade.withValues(alpha: math.min(alpha, 1));
  }
  if (decoration.borderWidth == null) return null;
  return _scaled(
    contrast ? colors.textMuted : colors.seamShade,
    decoration.seam > 0 ? decoration.seam : 0.6,
  );
}

Color _scaled(Color c, double by) =>
    c.withValues(alpha: c.a * by.clamp(0.0, 1.0));

/// An [ApplianceSurface] that moves to a new [decoration], as a button that
/// goes down and comes up. With Reduce Motion it doesn't bounce.
///
/// ```dart
/// AnimatedApplianceSurface(decoration: pressed ? ApplianceSurfaceDecoration.keyDown(colors) : ApplianceSurfaceDecoration.key(colors), child: const Text('Start'))
/// ```
class AnimatedApplianceSurface extends StatefulWidget {
  /// [child] on a surface that moves to [decoration].
  const AnimatedApplianceSurface({
    super.key,
    required this.decoration,
    this.child,
    this.merge,
  });

  /// The surface to move to.
  final ApplianceSurfaceDecoration decoration;

  /// The content.
  final Widget? child;

  /// Whether a raised surface on a panel stands in a recess, as
  /// [ApplianceSurface.merge].
  final ApplianceMerge? merge;

  @override
  State<AnimatedApplianceSurface> createState() =>
      _AnimatedApplianceSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ApplianceSurfaceDecoration>(
          'decoration',
          decoration,
        ),
      )
      ..add(EnumProperty<ApplianceMerge>('merge', merge, defaultValue: null));
  }
}

class _AnimatedApplianceSurfaceState extends State<AnimatedApplianceSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late ApplianceSurfaceDecoration _from = widget.decoration;
  late ApplianceSurfaceDecoration _to = widget.decoration;

  // Both ends drawn at the theme's corners, so a part's own corners ease
  // with the rest of the face and follow a change of shapeScheme.
  ApplianceSurfaceDecoration _now(
    ApplianceThemeData theme,
    TextDirection direction,
  ) => ApplianceSurfaceDecoration.lerp(
    _from.resolveCorners(theme, direction),
    _to.resolveCorners(theme, direction),
    _t.value,
  );

  @override
  void didUpdateWidget(AnimatedApplianceSurface old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    final going = widget.decoration;
    final down = going.lift < _to.lift || going.travel > _to.travel;
    final up = going.lift > _to.lift || going.travel < _to.travel;
    _from = _now(
      ApplianceTheme.of(context),
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
    _to = going;
    final policy = RawMotionPolicy.of(context);
    final token = down
        ? applianceSpringOf(ApplianceTheme.of(context).motion.press)
        : up
        ? applianceSpringOf(ApplianceTheme.of(context).motion.release)
        : applianceSpringOf(ApplianceTheme.of(context).motion.lamp);
    _t
      ..value = 0
      ..springTo(
        1,
        down || up
            ? policy.spatial(
                dampingRatio: token.dampingRatio,
                stiffness: token.stiffness,
              )
            : policy.effects(
                dampingRatio: token.dampingRatio,
                stiffness: token.stiffness,
              ),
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
    builder: (context, child) {
      final surface = ApplianceSurface(
        decoration: _now(
          ApplianceTheme.of(context),
          Directionality.maybeOf(context) ?? TextDirection.ltr,
        ),
        merge: widget.merge,
        child: child,
      );
      return surface;
    },
    child: widget.child,
  );
}

/// The background of a page or a bar: plastic from [ApplianceColors.housingTop]
/// to [ApplianceColors.housingBottom] with the texture of the theme. With high
/// contrast it has no texture.
///
/// ```dart
/// ApplianceHousing(seam: AxisDirection.down, child: bar)
/// ```
class ApplianceHousing extends StatefulWidget {
  /// [child] on the background.
  const ApplianceHousing({super.key, this.seam, this.color, this.child});

  /// The edge with a line, as the lower one of a bar at the top; null for none.
  final AxisDirection? seam;

  /// One colour for the background; null uses those of the theme.
  final Color? color;

  /// The content.
  final Widget? child;

  @override
  State<ApplianceHousing> createState() => _ApplianceHousingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AxisDirection>('seam', seam, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _ApplianceHousingState extends State<ApplianceHousing> {
  // One grain tile for every housing on screen, drawn when the first comes
  // and let go when the last goes.
  ui.Image? _grain;

  ui.Image get _tile => _grain ??= _GrainTile.acquire();

  @override
  void dispose() {
    if (_grain != null) _GrainTile.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final texture = contrast ? ApplianceTexture.none : theme.texture;
    final speckled = switch (texture.kind) {
      ApplianceTextureKind.grain ||
      ApplianceTextureKind.stipple ||
      ApplianceTextureKind.satin => texture.isVisible,
      _ => false,
    };
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final decoration = texture.decoration;
    final tint = widget.color;
    final plastic = tint == null
        ? theme.colors
        : theme.colors.copyWith(housingTop: tint, housingBottom: tint);
    final seam = _Seam(
      edge: widget.seam,
      width: theme.moulding.seamWidth,
      colors: theme.colors,
      rtl: rtl,
      contrast: contrast,
    );
    return RepaintBoundary(
      child: CustomPaint(
        painter: _HousingPainter(
          colors: plastic,
          texture: decoration == null ? texture : ApplianceTexture.none,
          grain: speckled && decoration == null ? _tile : null,
          seam: decoration == null ? seam : null,
        ),
        // An app's own decoration lies over the housing's light, its
        // parting line over that.
        child: decoration == null
            ? widget.child
            : DecoratedBox(
                decoration: decoration,
                child: CustomPaint(
                  painter: _HousingPainter(
                    colors: theme.colors,
                    texture: null,
                    grain: null,
                    seam: seam,
                  ),
                  child: widget.child,
                ),
              ),
      ),
    );
  }
}

// A housing's parting line along [edge]: a shaded line and a lit one, each
// half [width].
@immutable
class _Seam {
  const _Seam({
    required this.edge,
    required this.width,
    required this.colors,
    required this.rtl,
    required this.contrast,
  });

  final AxisDirection? edge;
  final double width;
  final ApplianceColors colors;
  final bool rtl;
  final bool contrast;

  void paint(Canvas canvas, Size size) {
    final edge = this.edge;
    if (edge == null || width <= 0) return;
    final dark = Paint()
      ..color = contrast ? colors.textMuted : colors.seamShade;
    final lit = Paint()..color = colors.seamLight;
    final half = width / 2;
    switch (edge) {
      case AxisDirection.down:
        canvas
          ..drawRect(
            Rect.fromLTWH(0, size.height - width, size.width, half),
            dark,
          )
          ..drawRect(
            Rect.fromLTWH(0, size.height - half, size.width, half),
            lit,
          );
      case AxisDirection.up:
        canvas
          ..drawRect(Rect.fromLTWH(0, 0, size.width, half), dark)
          ..drawRect(Rect.fromLTWH(0, half, size.width, half), lit);
      case AxisDirection.right || AxisDirection.left:
        // The panel's end side, by reading direction.
        final atRight = (edge == AxisDirection.right) != rtl;
        final x = atRight ? size.width - width : 0.0;
        canvas
          ..drawRect(
            Rect.fromLTWH(x, 0, half, size.height),
            atRight ? dark : lit,
          )
          ..drawRect(
            Rect.fromLTWH(x + half, 0, half, size.height),
            atRight ? lit : dark,
          );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Seam &&
      other.edge == edge &&
      other.width == width &&
      other.colors == colors &&
      other.rtl == rtl &&
      other.contrast == contrast;

  @override
  int get hashCode => Object.hash(edge, width, colors, rtl, contrast);
}

class _HousingPainter extends CustomPainter {
  _HousingPainter({
    required this.colors,
    required this.texture,
    required this.grain,
    required this.seam,
  });

  final ApplianceColors colors;
  // Null paints no plastic: the parting line alone, over a decoration.
  final ApplianceTexture? texture;
  final ui.Image? grain;
  final _Seam? seam;

  @override
  void paint(Canvas canvas, Size size) {
    final texture = this.texture;
    if (texture != null) {
      final rect = Offset.zero & size;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RawGradient.linear(rect.topCenter, rect.bottomCenter, [
            colors.housingTop,
            colors.housingBottom,
          ]),
      );
      if (texture.isVisible) _paintTexture(canvas, rect, texture);
    }
    seam?.paint(canvas, size);
  }

  void _paintTexture(Canvas canvas, Rect rect, ApplianceTexture texture) {
    final night = colors.brightness == Brightness.dark;
    final k = texture.strength;
    final s = texture.scale;
    final tile = grain;
    switch (texture.kind) {
      case ApplianceTextureKind.smooth:
        return;
      case ApplianceTextureKind.grain ||
          ApplianceTextureKind.stipple ||
          ApplianceTextureKind.satin:
        if (tile == null) return;
        // The one speckle tile: fine (grain), twice as coarse (stipple), or
        // drawn out into brushed streaks across (satin).
        final (sx, sy, a) = switch (texture.kind) {
          ApplianceTextureKind.stipple => (1.0 * s, 1.0 * s, 1.15),
          ApplianceTextureKind.satin => (12.0 * s, 0.5 * s, 0.8),
          _ => (0.5 * s, 0.5 * s, 1.0),
        };
        canvas.drawRect(
          rect,
          Paint()
            ..shader = ImageShader(
              tile,
              TileMode.repeated,
              TileMode.repeated,
              Matrix4.diagonal3Values(sx, sy, 1).storage,
            )
            ..color = Color.fromRGBO(
              0,
              0,
              0,
              math.min(1, (night ? 0.5 : 0.35) * a * k),
            ),
        );
      case ApplianceTextureKind.ribbed:
        // Raised ribs across: a lit top and a shaded foot on each.
        final pitch = 6 * s;
        final lit = Paint()
          ..color = colors.highlight.withValues(
            alpha: colors.highlight.a * math.min(1, 0.6 * k),
          );
        final shade = Paint()
          ..color = colors.shade.withValues(
            alpha: math.min(1, (night ? 0.3 : 0.12) * k),
          );
        for (var y = rect.top; y < rect.bottom; y += pitch) {
          canvas
            ..drawRect(Rect.fromLTWH(rect.left, y, rect.width, 1), lit)
            ..drawRect(
              Rect.fromLTWH(rect.left, y + pitch / 2, rect.width, 1),
              shade,
            );
        }
      case ApplianceTextureKind.perforated:
        // A grille: round holes on a square pitch, each with a lit lower lip.
        final pitch = 8 * s;
        final holes = tileShader(
          (ApplianceTextureKind.perforated, s),
          size: Size.square(pitch),
          draw: (canvas) => canvas.drawCircle(
            Offset(pitch / 2, pitch / 2),
            1.5 * s,
            Paint()..color = const Color(0xFFFFFFFF),
          ),
        );
        // Whole holes, as many as have their middle inside.
        final area = Size(
          (rect.width / pitch - 0.5).ceil() * pitch,
          (rect.height / pitch - 0.5).ceil() * pitch,
        );
        for (final (dy, color) in [
          (
            0.75 * s,
            colors.seamLight.withValues(
              alpha: colors.seamLight.a * math.min(1, k),
            ),
          ),
          (
            0.0,
            colors.shade.withValues(
              alpha: math.min(1, (night ? 0.6 : 0.3) * k),
            ),
          ),
        ]) {
          canvas
            ..save()
            ..translate(rect.left, rect.top + dy)
            ..drawRect(
              Offset.zero & area,
              Paint()
                ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
                ..shader = holes,
            )
            ..restore();
        }
    }
  }

  @override
  bool shouldRepaint(_HousingPainter old) =>
      old.colors != colors ||
      old.texture != texture ||
      old.grain != grain ||
      old.seam != seam;
}

// The moulded grain: a 128 px tile of fine speckle, light and dark, drawn
// once at twice its size and tiled, so it stays crisp on a dense screen and
// costs nothing on scroll. Counted: drawn for the first housing, disposed
// with the last.
abstract final class _GrainTile {
  static ui.Image? _image;
  static int _users = 0;

  static ui.Image acquire() {
    _users++;
    return _image ??= _draw();
  }

  static void release() {
    if (--_users > 0) return;
    _image?.dispose();
    _image = null;
  }
}

ui.Image _draw() {
  const size = 256;
  final random = math.Random(7);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  List<double> speckle(int count) => [
    for (var i = 0; i < count; i++) ...[
      random.nextInt(size) + 0.5,
      random.nextInt(size) + 0.5,
    ],
  ];
  canvas
    ..drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(speckle(9000)),
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0x1A000000),
    )
    ..drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(speckle(7000)),
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0x24FFFFFF),
    );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(size, size);
  picture.dispose();
  return image;
}

/// A small light that is on or off. A screen reader doesn't read it, so say
/// what it means in the text beside it.
///
/// ```dart
/// ApplianceLamp(lit: unread)
/// ```
class ApplianceLamp extends StatefulWidget {
  /// A light that is on when [lit].
  const ApplianceLamp({
    super.key,
    required this.lit,
    this.size,
    this.color,
    this.style,
  });

  /// Whether it is on.
  final bool lit;

  /// The diameter, or the height of a long one; null uses that of [style] and
  /// then that of the theme.
  final double? size;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// The form, size and glow; null uses [ApplianceThemeData.lamp].
  final ApplianceLampStyle? style;

  @override
  State<ApplianceLamp> createState() => _ApplianceLampState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('lit', value: lit, ifTrue: 'lit', ifFalse: 'out'))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<ApplianceLampStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The size of a light of [form]: a pill is twice as long as high, and a bar
/// three times.
Size applianceLampBox(ApplianceLampForm form, double size) => switch (form) {
  ApplianceLampForm.pill => Size(size * 2, size),
  ApplianceLampForm.bar => Size(size * 3, size),
  _ => Size.square(size),
};

/// The largest size up to [size] at which a light of [form] is no longer than
/// [maxLength], so that a long one doesn't touch what is beside it.
///
/// ```dart
/// ApplianceLamp(lit: on, size: applianceLampFit(theme.lamp.form, 7, 12))
/// ```
double applianceLampFit(ApplianceLampForm form, double size, double maxLength) {
  final length = applianceLampBox(form, size).width;
  return length <= maxLength ? size : size * math.max(0.0, maxLength) / length;
}

/// The outline of a light of [form].
ShapeBorder applianceLampShape(ApplianceLampForm form, double size) =>
    switch (form) {
      ApplianceLampForm.dot || ApplianceLampForm.ring => const CircleBorder(),
      ApplianceLampForm.pill => const StadiumBorder(),
      ApplianceLampForm.square => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      ApplianceLampForm.bar => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
    };

class _ApplianceLampState extends State<ApplianceLamp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: widget.lit ? 1 : 0,
  );

  @override
  void didUpdateWidget(ApplianceLamp old) {
    super.didUpdateWidget(old);
    if (old.lit == widget.lit) return;
    _t.springTo(
      widget.lit ? 1 : 0,
      RawMotionPolicy.of(context).effects(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lamp)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lamp)
            .stiffness,
      ),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final colors = theme.colors;
    final style = widget.style ?? theme.lamp;
    final size = widget.size ?? widget.style?.size ?? theme.lamp.size;
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: applianceLampBox(style.form, size),
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, _) => CustomPaint(
            painter: _LampPainter(
              _t.value.clamp(0.0, 1.0),
              widget.color ?? colors.signal,
              colors,
              style.form,
              style.glow,
            ),
          ),
        ),
      ),
    );
  }
}

class _LampPainter extends CustomPainter {
  _LampPainter(this.lit, this.light, this.colors, this.form, this.glow);

  final double lit;
  final Color light;
  final ApplianceColors colors;
  final ApplianceLampForm form;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (form != ApplianceLampForm.dot) return _paintShaped(canvas, size);
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final night = colors.brightness == Brightness.dark;
    if (lit > 0 && glow > 0) {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(
          Rect.fromCircle(center: c, radius: r * (1 + 0.4 * glow)),
          r * (1 + 0.4 * glow),
          r * (1 + 0.4 * glow),
        ),
        color: light.withValues(
          alpha: math.min(1, (night ? 0.55 : 0.4) * lit * glow),
        ),
        sigma: r * 0.9 * glow,
      );
    }
    final hot = HSLColor.fromColor(light);
    final lens = [
      Color.lerp(
        colors.lampOff,
        hot.withLightness(math.min(0.95, hot.lightness + 0.42)).toColor(),
        lit,
      )!,
      Color.lerp(colors.lampOff, light, lit)!,
      Color.lerp(
        Color.lerp(colors.lampOff, colors.shade, 0.25)!,
        hot.withLightness(math.max(0.2, hot.lightness - 0.12)).toColor(),
        lit,
      )!,
    ];
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RawGradient.radial(
          c.translate(-r * 0.1, -r * 0.25),
          r * 1.1,
          lens,
          const [0, 0.55, 1],
        ),
    );
    // An unlit lens sits in a little well: shaded along its top.
    canvas.drawCircle(
      c,
      r - 0.25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = colors.shade.withValues(alpha: (night ? 0.5 : 0.25)),
    );
  }

  // A pill, ring, square or bar: the same lens, glow and well as a round
  // LED, in its outline.
  void _paintShaped(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final h = size.shortestSide;
    final night = colors.brightness == Brightness.dark;
    final outline = applianceLampShape(form, h).getOuterPath(rect);
    if (lit > 0 && glow > 0) {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(rect.inflate(h * 0.2 * glow), 0, 0),
        color: light.withValues(
          alpha: math.min(1, (night ? 0.55 : 0.4) * lit * glow),
        ),
        sigma: h * 0.45 * glow,
        shape: applianceLampShape(form, h),
      );
    }
    final hot = HSLColor.fromColor(light);
    canvas.drawPath(
      outline,
      Paint()
        ..shader = RawGradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [
            Color.lerp(
              colors.lampOff,
              hot.withLightness(math.min(0.95, hot.lightness + 0.42)).toColor(),
              lit,
            )!,
            Color.lerp(colors.lampOff, light, lit)!,
            Color.lerp(
              Color.lerp(colors.lampOff, colors.shade, 0.25)!,
              hot.withLightness(math.max(0.2, hot.lightness - 0.12)).toColor(),
              lit,
            )!,
          ],
          const [0, 0.55, 1],
        ),
    );
    if (form == ApplianceLampForm.ring) {
      // The ring's dark centre: a lens in a lit collar.
      canvas.drawCircle(
        rect.center,
        h * 0.22,
        Paint()..color = Color.lerp(colors.lampOff, colors.shade, 0.35)!,
      );
    }
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = colors.shade.withValues(alpha: (night ? 0.5 : 0.25)),
    );
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      old.lit != lit ||
      old.light != light ||
      old.colors != colors ||
      old.form != form ||
      old.glow != glow;
}

/// Puts a style on an [ApplianceSurfaceDecoration]: its `backgroundColor`,
/// `foregroundColor`, border, corners, depth and shadows.
extension ApplianceStyleFace on RawStyleOf {
  // A plain colour keeps the error or disabled ink, including on a face
  // that normally has only moulded relief.
  (Color?, double?) _rule(
    ApplianceSurfaceDecoration decoration,
    ApplianceColors? colors,
  ) {
    final line = side?.color;
    final rim = sideColor;
    if (line == null && rim == null) return (null, null);
    final error = states.contains(WidgetState.error);
    final disabled = states.contains(WidgetState.disabled);
    if (colors == null || (!error && !disabled)) return (line ?? rim, null);
    final rest = at(
      states.difference(const {WidgetState.error, WidgetState.disabled}),
    );
    if (line != null && line != rest.side?.color) {
      return (line, disabled && !error ? 0 : null);
    }
    if (rim != null && rim != rest.sideColor) {
      return (rim, disabled && !error ? 0 : null);
    }
    if (error) return (colors.danger, null);
    final width = side?.style == BorderStyle.none
        ? 0.0
        : side?.width ?? decoration.edgeWidth;
    return (_clear, width);
  }

  /// [decoration] with the values of these styles. With [colors] an error or a
  /// disabled component keeps the border of the theme. Without [corners] the
  /// corners stay as they are, as for a button in a group.
  ApplianceSurfaceDecoration on(
    ApplianceSurfaceDecoration decoration, {
    bool corners = true,
    ApplianceColors? colors,
  }) {
    final fill = backgroundColor;
    final foreground = foregroundColor;
    final side = this.side;
    final (edge, rimWidth) = _rule(decoration, colors);
    final own = corners ? this.corners : null;
    final shape = corners ? this.shape : null;
    // A shape's radii win; else a style's borderRadius.
    final radii = applianceRadiiOf(shape) ?? (corners ? borderRadius : null);
    // A border Appliance has no radii for is moulded along its own path.
    final outline = radii == null ? shape : null;
    final depth = this.depth;
    final shadows = this.shadows;
    if (fill == null &&
        foreground == null &&
        edge == null &&
        own == null &&
        radii == null &&
        outline == null &&
        depth == null &&
        shadows == null) {
      return decoration;
    }
    return decoration.copyWith(
      top: fill,
      bottom: fill,
      foreground: foreground,
      edge: edge,
      edgeWidth: side?.style == BorderStyle.none ? 0 : side?.width,
      borderWidth: rimWidth,
      corners: own,
      borderRadius: radii,
      shape: outline,
      // A round part (a radio key, a knob) takes an app's outline as given.
      circle:
          decoration.circle && (own != null || radii != null || outline != null)
          ? false
          : null,
      lift: depth,
      shadows: shadows,
    );
  }

  /// [base] with the `textStyle` of these styles over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// [decoration] with only the border, the depth and the shadows of these
  /// styles, as for the buttons of a stepper.
  ApplianceSurfaceDecoration borderOn(
    ApplianceSurfaceDecoration decoration, {
    ApplianceColors? colors,
  }) {
    final side = this.side;
    final (edge, rimWidth) = _rule(decoration, colors);
    final depth = this.depth;
    final shadows = this.shadows;
    if (edge == null && side == null && depth == null && shadows == null) {
      return decoration;
    }
    return decoration.copyWith(
      edge: edge,
      edgeWidth: side?.style == BorderStyle.none ? 0 : side?.width,
      borderWidth: rimWidth,
      lift: depth,
      shadows: shadows,
    );
  }

  /// The size of a component that is [base] by default, as these styles set it,
  /// in the way of Material's buttons.
  Size sizeOf(Size base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    double side(double base, double? fixed, double? min, double? max) {
      final v = fixed != null && fixed.isFinite ? fixed : base;
      final hi = max ?? double.infinity;
      final lo = math.min(min ?? 0, hi);
      return v.clamp(lo, hi);
    }

    return Size(
      side(base.width, fixed?.width, min?.width, max?.width),
      side(base.height, fixed?.height, min?.height, max?.height),
    );
  }

  /// The limits of these styles for the size of a component; null when they set
  /// none.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// [child] in [sizeConstraints], or as it is when there are none.
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };

  /// The side of a square component that is [base] by default, as these styles
  /// set it.
  double squareOf(double base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    final asked = fixed == null
        ? double.infinity
        : math.min(
            fixed.width.isFinite ? fixed.width : double.infinity,
            fixed.height.isFinite ? fixed.height : double.infinity,
          );
    final hi = max == null ? double.infinity : max.shortestSide;
    final lo = math.min(min == null ? 0.0 : min.longestSide, hi);
    return (asked.isFinite ? asked : base).clamp(lo, hi);
  }

  /// The limits [base] with the sizes of these styles, in the way of Material's
  /// buttons.
  BoxConstraints boxOf(BoxConstraints base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    var box = BoxConstraints(
      minWidth: min?.width ?? base.minWidth,
      minHeight: min?.height ?? base.minHeight,
      maxWidth: max?.width ?? base.maxWidth,
      maxHeight: max?.height ?? base.maxHeight,
    ).normalize();
    if (fixed != null) {
      double held(double asked, double? lo, double? hi) {
        final least = lo ?? 0.0;
        return asked.clamp(least, math.max(least, hi ?? double.infinity));
      }

      if (fixed.width.isFinite) {
        final w = held(fixed.width, min?.width, max?.width);
        box = box.copyWith(minWidth: w, maxWidth: w);
      }
      if (fixed.height.isFinite) {
        final h = held(fixed.height, min?.height, max?.height);
        box = box.copyWith(minHeight: h, maxHeight: h);
      }
    }
    return box;
  }
}

/// The height of a control that is [height] high at the normal text size, at
/// the user's text size. A field and a button side by side grow equally.
double applianceGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      ApplianceTheme.of(context).textTheme.body,
    );

/// [child] with a target that a finger or the pointer can press: at least as
/// large as the theme says, and larger when the `tapTargetSize` in [layered]
/// is.
Widget applianceTapTarget(
  BuildContext context,
  RawStyleOf? layered, {
  AlignmentGeometry alignment = AlignmentDirectional.center,
  required Widget child,
}) {
  final asked = layered?.tapTargetSize;
  if (asked == null) {
    return RawTapTargetPadding(alignment: alignment, child: child);
  }
  final floor = RawTapTargets.of(context).sizeOn();
  return RawTapTargetPadding(
    minSize: Size(
      math.max(asked.width, floor.width),
      math.max(asked.height, floor.height),
    ),
    alignment: alignment,
    child: child,
  );
}
