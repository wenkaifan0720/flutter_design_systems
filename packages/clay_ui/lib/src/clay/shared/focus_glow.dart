import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'sprites.dart';

/// The soft glow a focused piece of clay catches, in [color] at [t]. Outside
/// ([inside] false) it lies on the ground round the face of [rect] (Clay's
/// corner of [radius], or [outline]), cut away under the face: a light (Clay's
/// focus colour, the accent's own by day, its pale ink by night) is a soft
/// bloom all round, the rim catching it; a dark one (an app's own) falls as
/// a deeper tinted shadow, heavier below, the part lifting on it. Inside, it rises from a recess's edge. No line:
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
  if (inside && short < 32) {
    // A small well (a box, a ring): its wall is too narrow to glow along
    // without reading as a line, so its floor lights from the middle, the
    // light fading before it reaches the wall.
    canvas
      ..clipPath(face)
      ..drawRect(
        rect,
        Paint()
          ..isAntiAlias = true
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: color.a * 0.8 * t),
              color.withValues(alpha: color.a * 0.5 * t),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
  } else if (inside) {
    final reach = math.min(6.0, short * 0.2);
    final glow = Paint()
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * 0.75 * t)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        math.max(1.0, math.min(4.5, short * 0.14)),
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
    final dark = color.computeLuminance() < 0.3;
    // A light spreads wide and soft, a haze rather than a band; a dark glow
    // stays close, a shadow.
    final reach = dark ? 4.0 : 6.0;
    final glow = Paint()
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * (dark ? 0.95 : 0.75) * t)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, dark ? 3 : 5);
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
