import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'sprites.dart';

/// The soft glow a focused piece of clay catches, in [color] at [t]. Outside
/// ([inside] false) it lies on the ground round the face of [rect] (Clay's
/// corner of [radius], or [outline]), cut away under the face: a dark glow
/// (the focus colour by day) falls as a deeper tinted shadow, heavier below,
/// the part lifting on it; a pale one (by night) is a bloom all round, the
/// rim catching the light. Inside, it rises from a recess's edge. No line:
/// both fade out over several pixels. Clay's keyboard focus.
void clayPaintFocusGlow(
  Canvas canvas,
  Rect rect,
  double radius,
  OutlinedBorder? outline,
  Color color,
  double t, {
  required bool inside,
  TextDirection? textDirection,
}) {
  if (t <= 0 || color.a <= 0 || rect.isEmpty) return;
  Path shapeAt(Rect box, double r) {
    if (outline != null) {
      return outline.getOuterPath(box, textDirection: textDirection);
    }
    final path = Path();
    clayAddShape(path, box, math.max(0, r));
    return path;
  }

  final short = rect.shortestSide;
  final face = shapeAt(rect, radius);
  canvas.save();
  if (inside) {
    // A small well (a box, a ring) takes a narrower glow, its floor kept.
    final reach = math.min(4.0, short * 0.14);
    final glow = Paint()
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * 0.9 * t)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        math.max(0.8, math.min(3.0, short * 0.1)),
      );
    canvas
      ..clipPath(face)
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(24))
          ..addPath(shapeAt(rect.deflate(reach), radius - reach), Offset.zero),
        glow,
      );
  } else {
    const reach = 4.0;
    final dark = color.computeLuminance() < 0.3;
    final glow = Paint()
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * 0.95 * t)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(24))
          ..addPath(face, Offset.zero),
      )
      ..drawPath(
        shapeAt(
          rect.inflate(reach).shift(Offset(0, dark ? 2 * t : 0)),
          radius + reach,
        ),
        glow,
      );
  }
  canvas.restore();
}
