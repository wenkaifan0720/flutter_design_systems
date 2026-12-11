import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'sprites.dart';

/// The soft glow a focused piece of clay catches, in [color] at [t]. Outside
/// ([inside] false) it lies on the ground round the face of [rect] (Clay's
/// corner of [radius], or [outline]), cut away under the face: a dark glow
/// (the focus colour by day) falls as a deeper tinted shadow pooled under
/// the foot, the part lifting on it; a pale one (by night) is a bloom
/// under the foot, rising a little at the sides, none above. Inside, it rises from a recess's
/// floor, deepest along its foot. No line: both fade out over several
/// pixels. Clay's keyboard focus.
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
    // The light gathers along the floor's foot, as the outside glow does
    // under a raised part: barely at its top, more at its sides.
    final reach = math.min(4.0, short * 0.14);
    final hole = Rect.fromLTRB(
      rect.left + reach * 0.7,
      rect.top + reach * 0.35,
      rect.right - reach * 0.7,
      rect.bottom - reach * 2,
    );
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
          ..addPath(shapeAt(hole, radius - reach * 0.7), Offset.zero),
        glow,
      );
  } else {
    const reach = 4.0;
    final dark = color.computeLuminance() < 0.3;
    // By day the tinted shadow pools under the foot (the part lifting on
    // it), only a breath of it at the sides and none above.
    final under = math.min(10.0, 4 + short * 0.12);
    final shadow = Rect.fromLTRB(
      rect.left - 1.5,
      rect.top + 2,
      rect.right + 1.5,
      rect.bottom + under * t,
    );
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
        dark
            ? shapeAt(shadow, radius + 1.5)
            : shapeAt(
                Rect.fromLTRB(
                  rect.left - reach * 0.5,
                  rect.top + reach * 0.5,
                  rect.right + reach * 0.5,
                  rect.bottom + reach * 1.8,
                ),
                radius + reach * 0.5,
              ),
        glow,
      );
  }
  canvas.restore();
}
