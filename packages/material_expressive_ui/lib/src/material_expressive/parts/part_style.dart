/// A part's own slots, resolved for its states: the part's theme under its
/// own `style:`. Internal: the parts that paint text, a ground or a line
/// read their slots through it, so an empty style draws the part as its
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
  /// The slots of [style] over [theme] in [states].
  ExpressivePartStyle(
    ExpressiveComponentThemeData theme,
    ExpressiveComponentThemeData? style, [
    this.states = const <WidgetState>{},
  ]) : slots = theme.layeredUnder(style);

  /// The layered slots.
  final ExpressiveComponentThemeData slots;

  /// The states the slots resolve for.
  final Set<WidgetState> states;

  /// The ground, or null.
  Color? get background => slots.backgroundColor?.resolve(states);

  /// The ink of words and glyphs, or null.
  Color? get foreground => slots.foregroundColor?.resolve(states);

  /// The edge's colour, or null.
  Color? get outline => expressiveStyleOutline(slots.outline, states);

  /// The edge, or null.
  BorderSide? get side => expressiveStyleSide(slots.side, states);

  /// The outline, or null.
  OutlinedBorder? get shape => slots.shape?.resolve(states);

  /// The corners over the outline, or null.
  RawCorners? get corners => slots.corners?.resolve(states);

  /// The space inside, or null.
  EdgeInsetsGeometry? get padding => slots.padding?.resolve(states);

  /// The least size, or null.
  Size? get minimumSize => slots.minimumSize?.resolve(states);

  /// The words' style over the part's own, or null.
  TextStyle? get textStyle => slots.textStyle?.resolve(states);

  /// The glyphs' size, or null.
  double? get iconSize => slots.iconSize?.resolve(states);

  /// The glyphs' colour, or null: [foreground]'s.
  Color? get iconColor => slots.iconColor?.resolve(states);

  /// The corners' radii, or null.
  BorderRadiusGeometry? get borderRadius => slots.borderRadius?.resolve(states);

  /// The most size, or null.
  Size? get maximumSize => slots.maximumSize?.resolve(states);

  /// The face's own size, or null.
  Size? get fixedSize => slots.fixedSize?.resolve(states);

  /// The cursor, or null.
  MouseCursor? get mouseCursor => slots.mouseCursor?.resolve(states);

  /// The shadow's elevation in dp, or null.
  double? get elevation => slots.elevation?.resolve(states);

  /// The raw shadows, or null.
  List<BoxShadow>? get shadows => slots.shadows?.resolve(states);

  /// The slots for the parts this part is made of (its buttons), or null
  /// when neither the theme nor the style gives any.
  ExpressiveComponentThemeData? get forParts => slots.isEmpty ? null : slots;

  /// The slots as they resolve in [extra] states as well as a part's own:
  /// what a part that stands in one state (the current page) hands on.
  ExpressiveComponentThemeData? forPartsIn(Set<WidgetState> extra) {
    if (slots.isEmpty) return null;
    WidgetStateProperty<T>? add<T>(WidgetStateProperty<T>? p) => p == null
        ? null
        : WidgetStateProperty.resolveWith<T>(
            (Set<WidgetState> states) =>
                p.resolve(<WidgetState>{...states, ...extra}),
          );
    return ExpressiveComponentThemeData(
      backgroundColor: add(slots.backgroundColor),
      foregroundColor: add(slots.foregroundColor),
      outline: add(slots.outline),
      overlayColor: add(slots.overlayColor),
      side: add(slots.side),
      shape: add(slots.shape),
      corners: add(slots.corners),
      padding: add(slots.padding),
      minimumSize: add(slots.minimumSize),
      textStyle: add(slots.textStyle),
      iconSize: add(slots.iconSize),
      iconColor: add(slots.iconColor),
      borderRadius: add(slots.borderRadius),
      maximumSize: add(slots.maximumSize),
      fixedSize: add(slots.fixedSize),
      alignment: slots.alignment,
      mouseCursor: add(slots.mouseCursor),
      elevation: add(slots.elevation),
      shadows: add(slots.shadows),
      tapTargetSize: slots.tapTargetSize,
      motion: slots.motion,
      backgroundBuilder: slots.backgroundBuilder == null
          ? null
          : (context, states, child) => slots.backgroundBuilder!(
              context,
              <WidgetState>{...states, ...extra},
              child,
            ),
      foregroundBuilder: slots.foregroundBuilder == null
          ? null
          : (context, states, child) => slots.foregroundBuilder!(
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

  /// [child] on the style's ground, in its outline and corners with its
  /// edge, elevation and shadows, its glyphs in the style's icon colour, between its
  /// least and most size (or at its own), with its builders under and round
  /// it, when the style gives any of them; [child] as given when it gives
  /// none.
  Widget paint(ExpressiveThemeData theme, Widget child) {
    final ground = background;
    var outline = slots.outlineIn(theme, states);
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
    final front = slots.foregroundBuilder;
    if (front != null) {
      out = Builder(builder: (context) => front(context, states, out));
    }
    final alignment = slots.alignment;
    if (alignment != null) {
      out = Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: out,
      );
    }
    final behind = slots.backgroundBuilder;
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
      // An elevation casts in the theme's light under the face.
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

/// The face's bounds: a style's [minimum], [maximum] and [fixed] sizes over
/// the part's own least size, [own]. A side the style fixes stands for that
/// side's own least (an app's 40 px field is 40 px, not the 56 px a field
/// keeps by default); [fixed] is held between the least and the most, as
/// Material's `ButtonStyleButton` holds it.
///
/// ```dart
/// expressiveFaceBounds(const Size(64, 56), fixed: const Size(200, 40))
/// ```
BoxConstraints expressiveFaceBounds(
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

/// The face's constraints from a style's [minimum], [maximum] and [fixed]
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
