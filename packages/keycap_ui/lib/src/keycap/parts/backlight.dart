import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawClipRRect, RawLinearGradient, paintSoftShadow;

import '../foot_light.dart';
import '../theme.dart';
import 'spring_value.dart';

/// The colour of the light for the keyboard focus: the hue of
/// [KeycapColors.focus], always as bright as a lamp.
Color keycapFocusLight(KeycapColors c) {
  final hsl = HSLColor.fromColor(c.focus.withValues(alpha: 1));
  if (hsl.lightness >= 0.7) return hsl.toColor();
  return hsl
      .withLightness(0.75)
      .withSaturation(math.max(hsl.saturation, 0.8))
      .toColor();
}

/// Draws the light for the keyboard focus in a row, a day or a cell, which has
/// no relief. It goes behind the text.
class KeycapFloorLight extends CustomPainter {
  /// Light in [color], with corners of [radius] or in [shape].
  const KeycapFloorLight(
    this.color, {
    this.radius = BorderRadius.zero,
    this.shape,
    this.direction = TextDirection.ltr,
  });

  /// The colour of the light; transparent draws nothing.
  final Color color;

  /// The corners.
  final BorderRadius radius;

  /// The shape, if it isn't a rectangle.
  final OutlinedBorder? shape;

  /// The text direction for the [shape].
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    final outline = shape;
    canvas.save();
    if (outline == null) {
      canvas.clipRRect(RawClipRRect.outlineOf(radius.toRRect(rect)));
    } else {
      canvas.clipPath(outline.getOuterPath(rect, textDirection: direction));
    }
    // The floor takes a little of the light all over.
    canvas.drawRect(
      rect,
      Paint()..color = color.withValues(alpha: color.a * 0.12),
    );
    // And the most along its front edge, where the light comes up.
    final reach = math.min(18.0, size.height * 0.5);
    canvas.drawRect(
      Rect.fromLTRB(0, size.height - reach, size.width, size.height),
      Paint()
        ..shader =
            RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0),
                color.withValues(alpha: color.a * 0.45),
                color.withValues(alpha: color.a * 0.9),
              ],
              stops: const [0, 0.62, 1],
            ).createShader(
              Rect.fromLTRB(0, size.height - reach, size.width, size.height),
            ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(KeycapFloorLight old) =>
      old.color != color ||
      old.radius != radius ||
      old.shape != shape ||
      old.direction != direction;
}

/// Draws the light for the keyboard focus behind a text without a surface, such
/// as a link.
class KeycapLegendLight extends CustomPainter {
  /// Light in [color] behind a text that is [inset] inside the box.
  const KeycapLegendLight(this.color, {this.inset = EdgeInsets.zero});

  /// The colour of the light; transparent draws nothing.
  final Color color;

  /// How far the text is inside the box.
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final words = inset.deflateRect(Offset.zero & size);
    final bar = Rect.fromLTRB(
      words.left,
      words.bottom - 2,
      words.right,
      words.bottom + 2,
    );
    paintSoftShadow(
      canvas,
      RRect.fromRectAndRadius(bar.inflate(1), const Radius.circular(3)),
      color: color.withValues(alpha: color.a * 0.7),
      sigma: 3,
    );
    paintSoftShadow(
      canvas,
      RRect.fromRectAndRadius(bar, const Radius.circular(2)),
      color: color,
      sigma: 1.6,
    );
  }

  @override
  bool shouldRepaint(KeycapLegendLight old) =>
      old.color != color || old.inset != inset;
}

/// Where a [KeycapLit] shows the light.
enum KeycapLight {
  /// Below the component, on the surface round it.
  foot,

  /// In the component ([KeycapFloorLight]).
  floor,

  /// Behind its text ([KeycapLegendLight]).
  legend,
}

/// Shows the light for the keyboard focus with [child] while [lit], for a
/// component without a relief.
///
/// ```dart
/// KeycapLit(lit: states.contains(WidgetState.focused), light: KeycapLight.floor, child: row)
/// ```
class KeycapLit extends StatelessWidget {
  /// [child] with a light while [lit].
  const KeycapLit({
    super.key,
    required this.lit,
    required this.child,
    this.light = KeycapLight.foot,
    this.radius = BorderRadius.zero,
    this.shape,
    this.inset = EdgeInsets.zero,
    this.color,
  });

  /// Whether the light is on.
  final bool lit;

  /// Where the light is.
  final KeycapLight light;

  /// The corners.
  final BorderRadius radius;

  /// The shape, if it isn't a rectangle.
  final OutlinedBorder? shape;

  /// How far the component is inside the box.
  final EdgeInsets inset;

  /// The colour of the light; null uses [keycapFocusLight].
  final Color? color;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final glow = color ?? keycapFocusLight(theme.colors);
    final direction = Directionality.of(context);
    return KeycapSpringValue(
      value: lit ? 1 : 0,
      spring: theme.motion.colour,
      spatial: false,
      builder: (context, t, child) {
        final now = glow.withValues(alpha: glow.a * t.clamp(0.0, 1.0));
        return CustomPaint(
          painter: switch (light) {
            KeycapLight.foot => KeycapFootLight(
              color: now,
              outline: shape ?? RoundedRectangleBorder(borderRadius: radius),
              direction: direction,
              inset: inset,
            ),
            KeycapLight.floor => KeycapFloorLight(
              now,
              radius: radius,
              shape: shape,
              direction: direction,
            ),
            KeycapLight.legend => KeycapLegendLight(now, inset: inset),
          },
          child: child,
        );
      },
      child: child,
    );
  }
}

/// The background of a row, a day or a cell, with the light for the keyboard
/// focus in it.
class KeycapLitFloor extends Decoration {
  /// A background in [color] with a light in [light].
  const KeycapLitFloor({
    required this.color,
    required this.light,
    this.borderRadius = BorderRadius.zero,
    this.shape,
  });

  /// The background.
  final Color color;

  /// The colour of the light; transparent shows none.
  final Color light;

  /// The corners.
  final BorderRadius borderRadius;

  /// The shape, if it isn't a rectangle. Its outline is drawn too.
  final OutlinedBorder? shape;

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      shape?.getOuterPath(rect, textDirection: textDirection) ??
      (Path()..addRRect(borderRadius.toRRect(rect)));

  @override
  KeycapLitFloor? lerpFrom(Decoration? a, double t) => a is KeycapLitFloor
      ? KeycapLitFloor(
          color: Color.lerp(a.color, color, t)!,
          light: Color.lerp(a.light, light, t)!,
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
          shape: t < 0.5 ? a.shape : shape,
        )
      : null;

  @override
  KeycapLitFloor? lerpTo(Decoration? b, double t) => b is KeycapLitFloor
      ? KeycapLitFloor(
          color: Color.lerp(color, b.color, t)!,
          light: Color.lerp(light, b.light, t)!,
          borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
          shape: t < 0.5 ? shape : b.shape,
        )
      : null;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _LitFloorPainter(this);

  @override
  bool operator ==(Object other) =>
      other is KeycapLitFloor &&
      other.color == color &&
      other.light == light &&
      other.borderRadius == borderRadius &&
      other.shape == shape;

  @override
  int get hashCode => Object.hash(color, light, borderRadius, shape);
}

class _LitFloorPainter extends BoxPainter {
  _LitFloorPainter(this.floor);

  final KeycapLitFloor floor;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final direction = configuration.textDirection ?? TextDirection.ltr;
    final outline = floor.shape;
    if (floor.color.a > 0) {
      final paint = Paint()..color = floor.color;
      if (outline == null) {
        canvas.drawRRect(floor.borderRadius.toRRect(rect), paint);
      } else {
        canvas.drawPath(
          outline.getOuterPath(rect, textDirection: direction),
          paint,
        );
      }
    }
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    KeycapFloorLight(
      floor.light,
      radius: floor.borderRadius,
      shape: outline,
      direction: direction,
    ).paint(canvas, size);
    canvas.restore();
    outline?.paint(canvas, rect, textDirection: direction);
  }
}
