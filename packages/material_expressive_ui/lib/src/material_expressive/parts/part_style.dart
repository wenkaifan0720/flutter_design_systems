/// A part's own style properties, resolved for its states: the part's theme under its
/// own `style:`. Internal: the parts that paint text, a background or a line
/// read their properties through it, so an empty style draws the part as its
/// tokens do.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../theme.dart';
import 'corners.dart';
import 'style_layers.dart';
import 'style_side.dart';

/// [style] (a part's own) over [theme] (its component theme), resolved for
/// [states].
@immutable
class ExpressivePartStyle {
  /// The properties of [style] over [theme] in [states].
  ExpressivePartStyle(
    ExpressiveComponentThemeData theme,
    ExpressiveComponentThemeData? style, [
    this.states = const <WidgetState>{},
  ]) : layered = theme.layeredUnder(style);

  /// The layered properties.
  final ExpressiveComponentThemeData layered;

  /// The states the properties resolve for.
  final Set<WidgetState> states;

  /// The background, or null.
  Color? get background => layered.backgroundColor?.resolve(states);

  /// The colour of text and icons, or null.
  Color? get foreground => layered.foregroundColor?.resolve(states);

  /// The edge's colour, or null.
  Color? get outline => expressiveStyleOutline(layered.outline, states);

  /// The edge, or null.
  BorderSide? get side => expressiveStyleSide(layered.side, states);

  /// The outline, or null.
  OutlinedBorder? get shape => layered.shape?.resolve(states);

  /// The corners over the outline, or null.
  RawCorners? get corners => layered.corners?.resolve(states);

  /// The space inside, or null.
  EdgeInsetsGeometry? get padding => layered.padding?.resolve(states);

  /// The least size, or null.
  Size? get minimumSize => layered.minimumSize?.resolve(states);

  /// The text's style over the part's own, or null.
  TextStyle? get textStyle => layered.textStyle?.resolve(states);

  /// The glyphs' size, or null.
  double? get iconSize => layered.iconSize?.resolve(states);

  /// The glyphs' colour, or null: [foreground]'s.
  Color? get iconColor => layered.iconColor?.resolve(states);

  /// The corners' radii, or null.
  BorderRadiusGeometry? get borderRadius =>
      layered.borderRadius?.resolve(states);

  /// The most size, or null.
  Size? get maximumSize => layered.maximumSize?.resolve(states);

  /// The container's own size, or null.
  Size? get fixedSize => layered.fixedSize?.resolve(states);

  /// The cursor, or null.
  MouseCursor? get mouseCursor => layered.mouseCursor?.resolve(states);

  /// The shadow's elevation in dp, or null.
  double? get elevation => layered.elevation?.resolve(states);

  /// The raw shadows, or null.
  List<BoxShadow>? get shadows => layered.shadows?.resolve(states);

  /// The properties for the parts this part is made of (its buttons), or null
  /// when neither the theme nor the style gives any.
  ExpressiveComponentThemeData? get forParts =>
      layered.isEmpty ? null : layered;

  /// The properties as they resolve in [extra] states as well as a part's own:
  /// what a part that stands in one state (the current page) hands on.
  ExpressiveComponentThemeData? forPartsIn(Set<WidgetState> extra) {
    if (layered.isEmpty) return null;
    WidgetStateProperty<T>? add<T>(WidgetStateProperty<T>? p) => p == null
        ? null
        : WidgetStateProperty.resolveWith<T>(
            (Set<WidgetState> states) =>
                p.resolve(<WidgetState>{...states, ...extra}),
          );
    return ExpressiveComponentThemeData(
      backgroundColor: add(layered.backgroundColor),
      foregroundColor: add(layered.foregroundColor),
      outline: add(layered.outline),
      overlayColor: add(layered.overlayColor),
      side: add(layered.side),
      shape: add(layered.shape),
      corners: add(layered.corners),
      padding: add(layered.padding),
      minimumSize: add(layered.minimumSize),
      textStyle: add(layered.textStyle),
      iconSize: add(layered.iconSize),
      iconColor: add(layered.iconColor),
      borderRadius: add(layered.borderRadius),
      maximumSize: add(layered.maximumSize),
      fixedSize: add(layered.fixedSize),
      alignment: layered.alignment,
      mouseCursor: add(layered.mouseCursor),
      elevation: add(layered.elevation),
      shadows: add(layered.shadows),
      tapTargetSize: layered.tapTargetSize,
      motion: layered.motion,
      backgroundBuilder: layered.backgroundBuilder == null
          ? null
          : (context, states, child) => layered.backgroundBuilder!(
              context,
              <WidgetState>{...states, ...extra},
              child,
            ),
      foregroundBuilder: layered.foregroundBuilder == null
          ? null
          : (context, states, child) => layered.foregroundBuilder!(
              context,
              <WidgetState>{...states, ...extra},
              child,
            ),
    );
  }

  /// [base] with the style's text style over it, in the style's foreground,
  /// else the text style's own colour, else [color], else [base]'s.
  TextStyle text(TextStyle base, {Color? color}) {
    final own = textStyle;
    final merged = own == null ? base : base.merge(own);
    final ink = foreground ?? own?.color ?? color;
    return ink == null ? merged : merged.copyWith(color: ink);
  }

  /// [child] on the style's background, in its outline and corners with its
  /// edge, elevation and shadows, its glyphs in the style's icon colour, between its
  /// least and most size (or at its own), with its builders under and round
  /// it, when the style gives any of them; [child] as given when it gives
  /// none.
  Widget paint(ExpressiveThemeData theme, Widget child) {
    final ground = background;
    var outline = layered.outlineIn(theme, states);
    final edge =
        side ??
        (this.outline == null ? null : BorderSide(color: this.outline!));
    final cornersGiven = corners;
    final raw = shadows;
    final lift = elevation;
    var out = child;
    final glyphs = iconColor;
    if (glyphs != null) {
      out = IconTheme.merge(
        data: IconThemeData(color: glyphs),
        child: out,
      );
    }
    final front = layered.foregroundBuilder;
    if (front != null) {
      out = Builder(builder: (context) => front(context, states, out));
    }
    final alignment = layered.alignment;
    if (alignment != null) {
      out = Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: out,
      );
    }
    final behind = layered.backgroundBuilder;
    if (ground != null ||
        outline != null ||
        edge != null ||
        cornersGiven != null ||
        raw != null ||
        lift != null ||
        behind != null) {
      outline ??= const RoundedRectangleBorder();
      if (cornersGiven != null) {
        outline = expressiveCornersOver(theme, cornersGiven, outline);
      }
      if (edge != null) outline = outline.copyWith(side: edge);
      final face = outline;
      if (behind != null) {
        out = Stack(
          children: [
            Positioned.fill(
              child: Builder(
                builder: (context) => ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: face,
                    textDirection: Directionality.maybeOf(context),
                  ),
                  child: behind(context, states, null),
                ),
              ),
            ),
            out,
          ],
        );
      }
      out = DecoratedBox(
        decoration: ShapeDecoration(color: ground, shape: face, shadows: raw),
        child: out,
      );
      // An elevation casts in the theme's light under the container.
      if (lift != null && lift > 0) {
        out = ExpressiveCastShadow(shape: face, elevation: lift, child: out);
      }
    }
    final constraints = expressiveSizeConstraints(
      minimumSize,
      maximumSize,
      fixedSize,
    );
    if (constraints != null) {
      out = ConstrainedBox(constraints: constraints, child: out);
    }
    return out;
  }
}

/// [child] over the shadows a style casts under [shape]: its [elevation]
/// in the theme's light, then its raw [shadows]; [child] alone when it gives
/// neither.
///
/// ```dart
/// ExpressiveCastShadow(shape: const StadiumBorder(), elevation: 3, child: const SizedBox(width: 96, height: 40))
/// ```
class ExpressiveCastShadow extends StatelessWidget {
  /// [child] over the shadows of [elevation] and [shadows] under [shape].
  const ExpressiveCastShadow({
    required this.shape,
    required this.child,
    this.elevation,
    this.shadows,
    super.key,
  });

  /// The outline the shadows follow.
  final ShapeBorder shape;

  /// The elevation in dp, or null.
  final double? elevation;

  /// The raw shadows, or null.
  final List<BoxShadow>? shadows;

  /// What stands over the shadows.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ShapeBorder>('shape', shape))
      ..add(DoubleProperty('elevation', elevation, defaultValue: null))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dp = elevation ?? 0;
    final raw = shadows ?? const <BoxShadow>[];
    if (dp <= 0 && raw.isEmpty) return child;
    return CustomPaint(
      painter: _CastShadow(
        context.expressiveTheme.elevation,
        shape,
        dp,
        raw,
        Directionality.maybeOf(context),
      ),
      child: child,
    );
  }
}

class _CastShadow extends CustomPainter {
  _CastShadow(this.light, this.shape, this.dp, this.raw, this.direction);
  final ExpressiveElevation light;
  final ShapeBorder shape;
  final double dp;
  final List<BoxShadow> raw;
  final TextDirection? direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (dp > 0) {
      light.paintShadow(
        canvas,
        shape.getOuterPath(rect, textDirection: direction),
        dp,
      );
    }
    for (final shadow in raw) {
      canvas.drawPath(
        shape.getOuterPath(
          rect.shift(shadow.offset).inflate(shadow.spreadRadius),
          textDirection: direction,
        ),
        shadow.toPaint(),
      );
    }
  }

  @override
  bool shouldRepaint(_CastShadow old) =>
      old.light != light ||
      old.shape != shape ||
      old.dp != dp ||
      !listEquals(old.raw, raw) ||
      old.direction != direction;
}

/// The container's bounds: a style's [minimum], [maximum] and [fixed] sizes over
/// the part's own least size, [own]. A side the style fixes stands for that
/// side's own least (an app's 40 px field is 40 px, not the 56 px a field
/// keeps by default); [fixed] is held between the least and the most, as
/// Material's `ButtonStyleButton` holds it.
///
/// ```dart
/// expressiveStyleBounds(const Size(64, 56), fixed: const Size(200, 40))
/// ```
BoxConstraints expressiveStyleBounds(
  Size own, {
  Size? minimum,
  Size? maximum,
  Size? fixed,
}) => expressiveSizeConstraints(
  Size(
    math.min(
      minimum?.width ?? (fixed != null && fixed.width.isFinite ? 0 : own.width),
      maximum?.width ?? double.infinity,
    ),
    math.min(
      minimum?.height ??
          (fixed != null && fixed.height.isFinite ? 0 : own.height),
      maximum?.height ?? double.infinity,
    ),
  ),
  maximum,
  fixed,
)!;

/// The container's constraints from a style's [minimum], [maximum] and [fixed]
/// sizes, as Material's `ButtonStyleButton` takes them: [fixed] held
/// between [minimum] and [maximum], an infinite side of [fixed] the least on
/// that side; null when none is given.
BoxConstraints? expressiveSizeConstraints(
  Size? minimum,
  Size? maximum,
  Size? fixed,
) {
  if (minimum == null && maximum == null && fixed == null) return null;
  var constraints = BoxConstraints(
    minWidth: minimum?.width ?? 0,
    minHeight: minimum?.height ?? 0,
    maxWidth: maximum?.width ?? double.infinity,
    maxHeight: maximum?.height ?? double.infinity,
  );
  if (fixed != null) {
    final size = constraints.constrain(fixed);
    if (size.width.isFinite) {
      constraints = constraints.copyWith(
        minWidth: size.width,
        maxWidth: size.width,
      );
    }
    if (size.height.isFinite) {
      constraints = constraints.copyWith(
        minHeight: size.height,
        maxHeight: size.height,
      );
    }
  }
  return constraints;
}
