/// Appliance's material: moulded plastic lit from the top, at three depths
/// ([ApplianceDepth]), joined at parting lines; the grained housing every
/// bar and panel surround is moulded in; the lamp; the focus backlight. Every
/// part paints with these, so a key, a field and a faceplate are one
/// material in one light.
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

/// A part's surface decoration, for a widget of your own that should look
/// moulded.
///
/// How one moulded part looks at one moment: its plastic (a gradient from
/// [top] to [bottom]), how far it stands out of or sinks into the panel
/// ([lift], 1 raised, 0 level, -1 sunken), whether it is seated at a parting
/// line ([seam]), how far a press has carried it in ([travel]), its corners
/// and its focus backlight. Every value lerps, so a press, a latch or a focus
/// moves continuously from one surface to the next.
@immutable
class ApplianceSurfaceDecoration with Diagnosticable {
  /// A surface.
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
  });

  /// A raised key's surface in [colors]: the key plastic, standing out.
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

  /// The same key held or latched down: in shade, sunk into the panel.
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

  /// A sunken well in [colors]: a field, a display window.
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

  /// A faceplate seated in the housing at a parting line, flush.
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

  /// The plastic at the top.
  final Color top;

  /// The plastic at the bottom.
  final Color bottom;

  /// 1 raised (a highlight on the top edge, a shade under), 0 level, -1
  /// sunken (a shade along the top inside edge, a highlighted lip under).
  final double lift;

  /// 1 when the surface is seated at a parting line (a faceplate), 0 when not.
  final double seam;

  /// How far a press has carried the surface (and its legend) into the panel,
  /// 0 to 1 of [ApplianceMoulding.travel].
  final double travel;

  /// The corners Appliance draws the surface with: the theme's step for the
  /// part ([ApplianceThemeData.radiusKey] and the rest).
  final BorderRadius radius;

  /// The step each corner takes when a part's style names its own
  /// (`RawStyle.corners`), drawn at the theme's [ApplianceThemeData.shapeScheme] where the surface is
  /// drawn ([resolveCorners]); a corner left null keeps [radius]'s. Null:
  /// every corner [radius]'s.
  final RawCorners? corners;

  /// Each corner's own radius, outside Appliance's bands: what a part's
  /// style's `shape` gives (as Material's `ButtonStyle.shape` takes any
  /// border), or what [corners] resolve to. It wins over [corners] and
  /// [radius]; a radius past half the surface's shorter side stands at that
  /// half, so a corner of `double.infinity` is a full round end. A [circle]
  /// stays round.
  final BorderRadiusGeometry? borderRadius;

  /// Whether the surface is round (a radio key, a knob): [radius] is ignored.
  final bool circle;

  /// The legend's colour on this surface.
  final Color foreground;

  /// The light a focused part's border is highlighted with from inside; clear when
  /// unfocused. The bezel carries the color of its emitter.
  final Color focus;

  /// Has no effect: focus lights no plate round a part. A raised part's light
  /// leaks from under it, a window lights its backlight and a printed part
  /// (a legend, a link) a lamp beside it, each crossing no letter.
  @Deprecated(
    'Focus lights no plate round a part: a printed part lights a lamp '
    'beside it. This has no effect.',
  )
  final double focusReach;

  /// A fine edge drawn over the surface's border (an error, high contrast); clear
  /// by default.
  final Color edge;

  /// [edge]'s width, inside the surface's outline: 1.5 unless a style's `side`
  /// gives its own.
  final double edgeWidth;

  /// Width of the moulded border when a disabled part receives an app side.
  /// A null width retains the material's ordinary relief and placement.
  final double? borderWidth;

  /// An outline of the app's own the surface is moulded to (a bevelled, notched
  /// or star border), its light and shade, border, edge and focus light all
  /// following the border's path; it wins over [radius] and [borderRadius].
  /// A [circle] stays round. Null: the rounded corners Appliance draws.
  final OutlinedBorder? shape;

  /// Shadows an app casts under the surface in place of a raised part's
  /// moulded shade; null keeps the moulded one.
  final List<BoxShadow>? shadows;

  /// The same part out of use: level with its panel and matte, seated at a
  /// faint parting line, its legend [ApplianceColors.textDisabled]: nothing
  /// left to press. Its plastic is the darker of a key's middle tone and the
  /// faceplate's, so it never stands brighter than a key in use (a brighter
  /// flat surface read as an outlined key, lit).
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
  );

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

  /// This surface with its [corners] drawn at [theme]'s, laid in [direction]:
  /// each step set at [ApplianceThemeData.shapeScheme]'s radius, as
  /// [borderRadius]. A surface with no [corners], or one whose
  /// [borderRadius] is given, is itself. [ApplianceSurface] calls it, so a
  /// part only names the steps.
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
      RawCorner.full => const Radius.circular(double.infinity),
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
      );

  /// Between [a] and [b] by [t].
  static ApplianceSurfaceDecoration lerp(
    ApplianceSurfaceDecoration a,
    ApplianceSurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double at(double x, double y) => x + (y - x) * t;
    return ApplianceSurfaceDecoration(
      top: Color.lerp(a.top, b.top, t)!,
      bottom: Color.lerp(a.bottom, b.bottom, t)!,
      lift: at(a.lift, b.lift),
      seam: at(a.seam, b.seam),
      travel: at(a.travel, b.travel),
      radius: BorderRadius.lerp(a.radius, b.radius, t)!,
      corners: t < 0.5 ? a.corners : b.corners,
      borderRadius: a.borderRadius == null && b.borderRadius == null
          ? null
          : BorderRadiusGeometry.lerp(_finite(a._radii), _finite(b._radii), t),
      circle: t < 0.5 ? a.circle : b.circle,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      focus: Color.lerp(a.focus, b.focus, t)!,
      focusReach: at(a.focusReach, b.focusReach),
      edge: Color.lerp(a.edge, b.edge, t)!,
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
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceSurfaceDecoration &&
      other.top == top &&
      other.bottom == bottom &&
      other.lift == lift &&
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

/// What an Appliance part stands on ([ApplianceGroundScope]): parts are
/// moulded from their host. On the housing a key stands proud and casts its
/// shade; on a panel, a card or a lid it sits in a recess moulded into that
/// panel, its parting line round it and no shade of its own; in a well it
/// rests on the well's floor.
enum ApplianceGround {
  /// The housing, the default: a key casts its shade on it.
  housing,

  /// A faceplate, a card, a dialog's or a sheet's lid.
  panel,

  /// A well moulded into its host: a field, a display, a group's tray.
  well,
}

/// Tells the Appliance parts below what they stand on. Appliance's panels,
/// dialogs and sheets set [ApplianceGround.panel] for what they hold and
/// every sunken surface sets [ApplianceGround.well]; put one round a host of
/// your own. With none above, a part stands on the housing, at no cost.
/// Read it with [maybeOf] or [of]; a key chooses whether to sit in a recess
/// on a panel ([ApplianceMerge], [ApplianceMergeScope],
/// [ApplianceThemeData.merges]).
///
/// ```dart
/// ApplianceGroundScope(ground: ApplianceGround.panel, child: ApplianceButton(onPressed: () {}, child: const Text('Start')))
/// ```
class ApplianceGroundScope extends InheritedWidget {
  /// [child] standing on [ground].
  const ApplianceGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What [child] stands on.
  final ApplianceGround ground;

  /// The scope round [context], or null with none above: the part stands on
  /// the housing.
  ///
  /// ```dart
  /// final onPanel = ApplianceGroundScope.maybeOf(context)?.ground == ApplianceGround.panel;
  /// ```
  static ApplianceGroundScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ApplianceGroundScope>();

  /// The ground [context] stands on: [ApplianceGround.housing] with no scope
  /// above.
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

/// A box that draws [child] on a part's surface, [decoration].
///
/// [child] on a moulded [decoration]: the plastic, its depth's light and shade,
/// its parting line, its focus backlight. The legend moves with a press.
///
/// ```dart
/// ApplianceSurface(decoration: ApplianceSurfaceDecoration.key(colors), child: const Text('Start'))
/// ```
class ApplianceSurface extends StatelessWidget {
  /// [child] on [decoration].
  const ApplianceSurface({
    super.key,
    required this.decoration,
    this.child,
    this.merge,
  });

  /// How the part looks now.
  final ApplianceSurfaceDecoration decoration;

  /// What stands on the surface.
  final Widget? child;

  /// Whether a key on a panel sits in a recess moulded into it
  /// ([ApplianceMerge.merge]) or stands proud with its own shade
  /// ([ApplianceMerge.separate]); null: the nearest [ApplianceMergeScope]'s,
  /// else the theme's for [ApplianceSurface] ([ApplianceThemeData.merges]).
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
    // On a panel a key sits in a recess moulded into it, up or pressed: the
    // recess's walls round it, no shade of its own on the panel. An app's
    // own shadows are kept.
    final seated =
        (face.lift > 0 || face.travel > 0) &&
        face.shadows == null &&
        !face.circle &&
        ApplianceGroundScope.of(context) == ApplianceGround.panel &&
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
                  // What stands in a sunken part rests on its floor.
                  child: face.lift < 0
                      ? ApplianceGroundScope(
                          ground: ApplianceGround.well,
                          child: child!,
                        )
                      : child!,
                ),
              ),
            ),
    );
    if (!seated) return painted;
    return CustomPaint(
      painter: _SocketPainter(
        face,
        theme.colors,
        direction,
        theme.moulding.light,
      ),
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
    final wall = key.inflate(_socketWall);
    final night = colors.brightness == Brightness.dark;
    canvas.drawDRRect(
      wall,
      key,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.shade.withValues(alpha: (night ? 0.55 : 0.2) * light),
            colors.shade.withValues(alpha: (night ? 0.3 : 0.08) * light),
            colors.seamLight.withValues(alpha: colors.seamLight.a * light),
          ],
          stops: const [0, 0.6, 1],
        ).createShader(wall.outerRect),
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

/// Paints [decoration] filling [rect] on [canvas] in [colors]: what
/// [ApplianceSurface] draws, for a part that paints its own (a switch's cap,
/// a selector's block). Under high [contrast] the edges darken. A surface's own
/// corners ([ApplianceSurfaceDecoration.borderRadius]) are laid in [textDirection]: a
/// start corner is the left one in left-to-right text. [moulding] sets how
/// strongly its light and shade read and how wide a focused border is.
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
      shape.getOuterPath(rect, textDirection: textDirection),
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
    final groove = r.inflate(1.5);
    canvas.drawDRRect(
      groove.shift(const Offset(0, 1)),
      groove,
      Paint()..color = _scaled(colors.seamLight, decoration.seam),
    );
    canvas.drawDRRect(
      groove,
      r,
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
      canvas.drawRRect(r.shift(s.offset).inflate(s.spreadRadius), s.toPaint());
    }
  } else if (raised > 0) {
    canvas
      ..drawRRect(
        r.shift(const Offset(0, 1.5)),
        Paint()
          ..color = shade.withValues(alpha: (night ? 0.3 : 0.12) * raised)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      )
      ..drawRRect(
        r.shift(const Offset(0, 1)),
        Paint()
          ..color = shade.withValues(alpha: (night ? 0.35 : 0.16) * raised)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
      );
  }

  // Focused, a raised key's lamp light leaks softly from under it onto the
  // housing, warm along its foot; the key covers the rest. A window (a
  // field, a display, a well) lights its backlight; a printed part (a text
  // key, a link, a crumb, a row, a cell) lights a lamp beside it. No line is
  // drawn round any of them.
  final leak = decoration.focus.a > 0 && raised > 0;
  final window = decoration.lift < -0.4;
  // The lamp's own light, warmed through the plastic, by day and by night.
  final focusLight = decoration.focus.a <= 0
      ? null
      : applianceFocusLight(
          decoration.focus,
          decoration.top,
          bottom: decoration.bottom,
          color: decoration.foreground,
        );
  if (leak) {
    paintApplianceLeak(canvas, r, focusLight!);
  }

  // A sunken part's lit lip, just under its bottom edge.
  if (sunk > 0) {
    canvas.drawDRRect(
      r.shift(const Offset(0, 1)).inflate(0.5),
      r.inflate(0.5),
      Paint()..color = _scaled(colors.seamLight, sunk),
    );
  }

  // The plastic.
  canvas.drawRRect(
    r,
    Paint()
      ..shader = decoration.top == decoration.bottom
          ? null
          : ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
              decoration.top,
              decoration.bottom,
            ])
      ..color = decoration.top,
  );

  canvas
    ..save()
    ..clipRRect(r);
  if (raised > 0) {
    // The light on the top edge, the shade on the bottom one.
    canvas
      ..drawDRRect(
        r,
        r.shift(const Offset(0, 1)),
        Paint()..color = _scaled(colors.highlight, raised),
      )
      ..drawDRRect(
        r,
        r.shift(const Offset(0, -1)),
        Paint()..color = shade.withValues(alpha: (night ? 0.2 : 0.08) * raised),
      );
  }
  if (sunk > 0) {
    // The panel's edge shades the top of the well: a blurred ring round the
    // well's shape dropped a little, clipped to the well.
    canvas.drawDRRect(
      r.inflate(8),
      r.shift(const Offset(0, 1.2)),
      Paint()
        ..color = shade.withValues(alpha: (night ? 0.6 : 0.22) * sunk)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
  }
  if (decoration.seam > 0) {
    // A faceplate's moulded top edge catches the light.
    canvas.drawDRRect(
      r,
      r.shift(const Offset(0, 1)),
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
        : r.inflate(0.5);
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

  if (focusLight != null && !leak) {
    if (window) {
      paintApplianceBacklight(canvas, r, focusLight);
    } else {
      // A pilot lamp lit in the theme's lamp colour.
      paintApplianceFocusLamp(
        canvas,
        applianceFocusLampAt(r.outerRect, textDirection),
        colors.signal.withValues(alpha: decoration.focus.a),
      );
    }
  }
}

// [paintApplianceFace] along [outline], an app's own border: the same
// plastic, light, shade, parting line, rim, edge and focus light, each laid
// along the border's path.
void _paintShapedFace(
  Canvas canvas,
  Path outline,
  Rect rect,
  ApplianceSurfaceDecoration decoration,
  ApplianceColors colors,
  bool contrast,
  ApplianceMoulding moulding,
  TextDirection textDirection,
) {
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
      canvas.drawPath(outline.shift(s.offset), s.toPaint());
    }
  } else if (raised > 0) {
    canvas
      ..drawPath(
        shifted(1.5),
        Paint()
          ..color = shade.withValues(alpha: (night ? 0.3 : 0.12) * raised)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      )
      ..drawPath(
        shifted(1),
        Paint()
          ..color = shade.withValues(alpha: (night ? 0.35 : 0.16) * raised)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
      );
  }
  // Focused, a raised key's light leaks softly from under it onto the
  // housing, as on a rounded face.
  // The lamp's own light, warmed through the plastic, by day and by night.
  final focusLight = decoration.focus.a <= 0
      ? null
      : applianceFocusLight(
          decoration.focus,
          decoration.top,
          bottom: decoration.bottom,
          color: decoration.foreground,
        );
  final leak = focusLight != null && raised > 0;
  if (leak) paintApplianceLeakPath(canvas, outline, focusLight);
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
          : ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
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
    canvas.drawPath(
      minus(Path()..addRect(rect.inflate(8)), shifted(1.2)),
      Paint()
        ..color = shade.withValues(alpha: (night ? 0.6 : 0.22) * sunk)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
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
  if (focusLight != null && !leak) {
    if (decoration.lift < -0.4) {
      paintApplianceBacklightPath(canvas, outline, rect, focusLight);
    } else {
      paintApplianceFocusLamp(
        canvas,
        applianceFocusLampAt(rect, textDirection),
        colors.signal.withValues(alpha: decoration.focus.a),
      );
    }
  }
}

/// [decoration] in [theme]'s corner style ([RawShapeScheme.corners]' `style`): a
/// rounded surface as it is; a bevelled, notched or other style moulds the surface
/// along that border at the surface's own radii. A round surface, or one with an
/// app's [ApplianceSurfaceDecoration.shape], keeps its own.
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

/// The emitted light over a surface running from [fill] to [bottom].
/// When the surface or its legend [color] is already bright, the emitter catches
/// a little more white light. The opacity of [focus] controls its intensity.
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

/// [ApplianceSurface] that moves to each new [decoration] on a spring, from
/// wherever it stands: a key going down firmly ([ApplianceMotion.press]),
/// coming back up with a little give ([ApplianceMotion.release]); a focus or
/// a change of plastic on the lamp's spring. Under Reduce Motion every
/// spring is critically damped.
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

  /// The surface to arrive at.
  final ApplianceSurfaceDecoration decoration;

  /// What stands on the surface.
  final Widget? child;

  /// Whether a key on a panel sits in a recess moulded into it, as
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

/// The page background every bar and page stands in.
///
/// The grained plastic every bar, panel surround and page is moulded in: a
/// gradient from [ApplianceColors.housingTop] to
/// [ApplianceColors.housingBottom] under a fine grain, painted once and
/// tiled. Content never sits on it directly: it sits on a faceplate. The
/// grain goes under the platform's high contrast and with
/// [ApplianceThemeData.texture] off.
///
/// [seam] draws a parting line on that edge (a top bar's bottom, a bottom
/// bar's top, a side panel's end).
///
/// ```dart
/// ApplianceHousing(seam: AxisDirection.down, child: bar)
/// ```
class ApplianceHousing extends StatefulWidget {
  /// [child] on the housing.
  const ApplianceHousing({super.key, this.seam, this.color, this.child});

  /// The edge a parting line runs along, if any.
  final AxisDirection? seam;

  /// The housing's plastic in one colour of the app's own (a bar's style's
  /// `fill`); null: [ApplianceColors.housingTop] to
  /// [ApplianceColors.housingBottom]. The texture and parting line stand over
  /// it as ever.
  final Color? color;

  /// What stands on it.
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
          ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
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
        final holes = <double>[];
        for (var y = rect.top + pitch / 2; y < rect.bottom; y += pitch) {
          for (var x = rect.left + pitch / 2; x < rect.right; x += pitch) {
            holes.addAll([x, y]);
          }
        }
        final at = Float32List.fromList(holes);
        canvas
          ..save()
          ..translate(0, 0.75 * s)
          ..drawRawPoints(
            ui.PointMode.points,
            at,
            Paint()
              ..strokeWidth = 3 * s
              ..strokeCap = StrokeCap.round
              ..color = colors.seamLight.withValues(
                alpha: colors.seamLight.a * math.min(1, k),
              ),
          )
          ..restore()
          ..drawRawPoints(
            ui.PointMode.points,
            at,
            Paint()
              ..strokeWidth = 3 * s
              ..strokeCap = StrokeCap.round
              ..color = colors.shade.withValues(
                alpha: math.min(1, (night ? 0.6 : 0.3) * k),
              ),
          );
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

/// A small indicator lamp: lit in the signal colour (it glows, more so in
/// dark mode) or out (a dark lens). It warms up and cools down on
/// [ApplianceMotion.lamp]'s spring. A lamp says nothing to a screen reader:
/// the part it belongs to says what it means.
///
/// ```dart
/// ApplianceLamp(lit: unread)
/// ```
class ApplianceLamp extends StatefulWidget {
  /// A lamp, [lit] or out.
  const ApplianceLamp({
    super.key,
    required this.lit,
    this.size,
    this.color,
    this.style,
  });

  /// Whether it is on.
  final bool lit;

  /// A round lamp's diameter, a long one's height: [style]'s size, else the
  /// theme's [ApplianceThemeData.lamp], when null.
  final double? size;

  /// Its light, the theme's signal when null.
  final Color? color;

  /// Its form, size and glow, over the theme's [ApplianceThemeData.lamp].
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

/// The box a lamp of [form] stands in at [size]: a round or square lamp a
/// square, a pill twice as long as it is high, a bar three times.
Size applianceLampBox(ApplianceLampForm form, double size) => switch (form) {
  ApplianceLampForm.pill => Size(size * 2, size),
  ApplianceLampForm.bar => Size(size * 3, size),
  _ => Size.square(size),
};

/// The size a lamp of [form] is drawn at to keep within [maxLength] along its
/// length: [size] while it fits, else smaller in its own proportions. A part
/// gives a pill or a bar the space it has (a corner short of its glyph, a
/// key's lens, the space between a cap's ribs) so the lamp keeps clear of
/// what is beside it; a round or square lamp is as long as it is high.
///
/// ```dart
/// ApplianceLamp(lit: on, size: applianceLampFit(theme.lamp.form, 7, 12))
/// ```
double applianceLampFit(ApplianceLampForm form, double size, double maxLength) {
  final length = applianceLampBox(form, size).width;
  return length <= maxLength ? size : size * math.max(0.0, maxLength) / length;
}

/// The outline of a lamp of [form]: what its lens fills and its light
/// brightens.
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
      canvas.drawCircle(
        c,
        r * (1 + 0.4 * glow),
        Paint()
          ..color = light.withValues(
            alpha: math.min(1, (night ? 0.55 : 0.4) * lit * glow),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.9 * glow),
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
        ..shader = ui.Gradient.radial(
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
      canvas.drawPath(
        applianceLampShape(form, h).getOuterPath(rect.inflate(h * 0.2 * glow)),
        Paint()
          ..color = light.withValues(
            alpha: math.min(1, (night ? 0.55 : 0.4) * lit * glow),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.45 * glow),
      );
    }
    final hot = HSLColor.fromColor(light);
    canvas.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.linear(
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

/// A part's style layers put on an [ApplianceSurfaceDecoration]: the style's `fill` (the
/// plastic, top and bottom), its `foreground` (the legend), its `edge` or
/// its `side`'s colour (a fine edge over the border). The depth, the light and
/// the corners stay the look's.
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

  /// [decoration] in these layers' colours. With [colors], its error or disabled
  /// rule keeps the theme colour under a plain app side.
  ///
  /// A `corners` names each corner's step (drawn at the theme's scale where
  /// the surface is drawn, [ApplianceSurfaceDecoration.resolveCorners]); a `shape` gives
  /// the corners as they are and wins.
  ///
  /// A round surface (a radio key, a switch cap, an avatar) takes a style's
  /// `shape`, `borderRadius` or `corners` as given. A key whose corners
  /// mean something else (one inside a composite whose outer corners take
  /// the style's) passes [corners] false.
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

  /// [base] with these layers' `textStyle` over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// [decoration] with these layers' border and relief only: `side` (or `edge`),
  /// `depth` and `shadows`; its colours and corners stay as they are. For a
  /// key inside a part whose `fill` and corners mean the part's own (a
  /// stepper's window, a toolbar's frame).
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

  /// A part's [base] size as these layers set it, as Material's buttons do:
  /// `fixedSize` (a side it leaves infinite keeps [base]'s), held within
  /// `minimumSize` and `maximumSize`. [base] itself when none is set.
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

  /// The constraints these layers' sizes give a part that has no size of
  /// its own (a tag, a plate round its content); null when none is set.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// [child] held to these layers' sizes ([sizeConstraints]); [child]
  /// itself when none is set.
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };

  /// A square part's [base] side as these layers set it: the shorter finite
  /// side of `fixedSize` (`Size.fromHeight(28)` gives 28), held within the
  /// longer side of `minimumSize` and the shorter of `maximumSize`.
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

  /// A part's [base] constraints as these layers set them, as Material's
  /// buttons do: `minimumSize` and `maximumSize` replace the least and
  /// the most, and `fixedSize` fixes each side it gives as finite, held
  /// within the style's own `minimumSize` and `maximumSize` (the part's
  /// own least gives way to it). [base] itself when none is set.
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

/// How tall a control [height] tall stands at the reader's text size: every
/// control grows by the body line, so a field, a select and a button side by
/// side stay one height and large text stays clear of their edges.
double applianceGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      ApplianceTheme.of(context).textTheme.body,
    );

/// [child] in its tap target: the base for what reaches it (40 for a
/// finger, 24 for a pointer), raised to [layered]'s `tapTargetSize` where
/// that is larger. A style never takes it under the base.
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
