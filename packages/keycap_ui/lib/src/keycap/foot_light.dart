/// Keyboard focus on a part that stands on the plate (a key, a well, a
/// tile): the keyboard's backlight spilling from under its foot, deepest
/// along the front, with no line round it. The look's one foot light: a
/// cap, a chart's well and a picker's all paint it. Not exported.
library;

import 'package:flutter/widgets.dart';

/// How far the foot light shows all round the foot.
const double keycapFootSpill = 2;

/// The spill's strength beside the light along the front.
const double keycapFootSpillAlpha = 0.4;

/// How far below the foot the light along the front reaches.
const double keycapFootFront = 5.5;

/// Paints the backlight spilling from under [foot] in [color]: faint all
/// round and full along the front, where the part stands off the plate, so
/// it never closes into a line round the part.
/// [draw] draws a rounded rectangle in the part's own outline (a shaped
/// cap's path); the canvas's own when null. What stands on the foot is
/// painted after it.
void paintKeycapFootLight(
  Canvas canvas,
  RRect foot,
  Color color, {
  void Function(RRect rect, Paint paint)? draw,
}) {
  if (color.a == 0) return;
  final put = draw ?? canvas.drawRRect;
  put(
    foot.inflate(keycapFootSpill),
    Paint()
      ..color = color.withValues(alpha: color.a * keycapFootSpillAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  put(
    foot.shift(const Offset(0, keycapFootFront)).inflate(1.5),
    Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
  );
}

/// Paints the light from under a focused part of [outline]'s shape.
class KeycapFootLight extends CustomPainter {
  /// The light in [color] round [outline], laid out for [direction], the
  /// part [inset] inside the box.
  KeycapFootLight({
    required this.color,
    required this.outline,
    required this.direction,
    this.inset = EdgeInsets.zero,
  });

  /// The light's colour, deepest along the front; clear paints nothing.
  final Color color;

  /// The part's shape.
  final OutlinedBorder outline;

  /// The reading direction the outline is laid out in.
  final TextDirection direction;

  /// How far inside the box the part lies.
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    paintKeycapFootLight(
      canvas,
      RRect.fromRectXY(inset.deflateRect(Offset.zero & size), 0, 0),
      color,
      draw: (rect, paint) => canvas.drawPath(
        outline.getOuterPath(rect.outerRect, textDirection: direction),
        paint,
      ),
    );
  }

  @override
  bool shouldRepaint(KeycapFootLight old) =>
      old.color != color ||
      old.outline != outline ||
      old.direction != direction ||
      old.inset != inset;
}
