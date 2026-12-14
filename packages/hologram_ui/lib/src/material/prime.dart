import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../parts/light_paint.dart' show hologramPrimeParts;

/// The check box's tick, [t] of its length drawn, in a box [s] wide. Not
/// exported.
Path hologramTickPath(double s, double t) {
  final a = Offset(s * 0.27, s * 0.52);
  final b = Offset(s * 0.43, s * 0.68);
  final e = Offset(s * 0.74, s * 0.34);
  final first = (a - b).distance;
  final second = (e - b).distance;
  final along = (first + second) * t;
  final path = Path()..moveTo(a.dx, a.dy);
  if (along <= first) {
    final p = Offset.lerp(a, b, along / first)!;
    path.lineTo(p.dx, p.dy);
  } else {
    final p = Offset.lerp(b, e, (along - first) / second)!;
    path
      ..lineTo(b.dx, b.dy)
      ..lineTo(p.dx, p.dy);
  }
  return path;
}

/// The tick's and the dash's stroke in a box [s] wide. Not exported.
Paint hologramTickPaint(double s, Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = s * 0.1 + 0.4
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Draws, once, every plain shape the parts paint besides the light: a
/// browser compiles a program for each kind of draw the first time it meets
/// it, and a first touch that meets one waits for it. At the device's
/// [scale], as the parts draw them. Not exported.
void hologramPrimeShapes(
  ui.Canvas canvas,
  double scale, {
  Color ink = const Color(0x80FFFFFF),
}) {
  canvas
    ..save()
    ..scale(scale);
  // Rules, scrims and blanks: plain rects, on and off the pixel grid.
  canvas
    ..drawRect(const Rect.fromLTWH(0, 0, 40, 1), Paint()..color = ink)
    ..drawRect(
      const Rect.fromLTWH(0, 2, 40, 6),
      Paint()
        ..color = ink
        ..isAntiAlias = false,
    )
    ..drawRect(const Rect.fromLTWH(0.3, 9.3, 20.4, 3.4), Paint()..color = ink)
    // Carets, stand-ins and rounded boxes.
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0.5, 14.5, 30, 10),
        const Radius.circular(3),
      ),
      Paint()..color = ink,
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(1.5, 14.5, 2, 18),
        const Radius.circular(1),
      ),
      Paint()..color = ink,
    )
    // Dots.
    ..drawCircle(const Offset(36, 20), 4, Paint()..color = ink)
    ..drawCircle(const Offset(36, 30), 2.5, Paint()..color = ink);
  // The tick as it checks and unchecks, and the dash. The last frames of an
  // uncheck draw a stub of a tick: a short convex stroke, which takes
  // another program than the long one.
  for (final t in const [0.005, 0.03, 0.08, 0.2, 0.45, 0.7, 1.0]) {
    canvas
      ..save()
      ..translate(0, 26 + t * 4)
      ..drawPath(hologramTickPath(20, t), hologramTickPaint(20, ink))
      ..restore();
  }
  for (final w in const [0.05, 1.0, 5.6]) {
    canvas.drawLine(
      Offset(10 - w, 38),
      Offset(10 + w, 38),
      hologramTickPaint(20, ink),
    );
  }
  // An upload's dashed frame: short round-capped strokes along a rounded
  // box, straight and round its corners.
  final dash = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  final frame = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 2, 36, 24),
        const Radius.circular(7),
      ),
    );
  for (final metric in frame.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += 9) {
      canvas.drawPath(metric.extractPath(d, d + 4.5), dash);
    }
  }
  // A spinner: its faint ring, and its arc's bloom and core, round-capped,
  // short and long.
  final ring = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  canvas.drawCircle(const Offset(20, 20), 9, ring);
  for (final (width, sweep) in const [(4.4, 1.1), (2.0, 1.1), (2.0, 4.7)]) {
    canvas.drawArc(
      const Rect.fromLTWH(11, 11, 18, 18),
      -1.57,
      sweep,
      false,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }
  // A skeleton's scan inside its rounded clip; an avatar's oval clip.
  canvas
    ..save()
    ..clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 40, 16),
        const Radius.circular(6),
      ),
    )
    ..drawRect(const Rect.fromLTWH(10, 0, 12, 16), Paint()..color = ink)
    ..restore()
    ..save()
    ..clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, 24, 24)))
    ..drawRect(const Rect.fromLTWH(0, 0, 24, 24), Paint()..color = ink)
    ..restore();
  canvas
    // Larger rounded boxes, round and elliptical, filled and stroked.
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 120, 48),
        const Radius.circular(14),
      ),
      Paint()..color = ink,
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 6, 60),
        const Radius.elliptical(3, 6),
      ),
      Paint()..color = ink,
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0.5, 0.5, 60, 24),
        const Radius.circular(8),
      ),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    )
    // A tour's scrim: the page with a rounded hole, filled even-odd.
    ..drawPath(
      Path()
        ..addRect(const Rect.fromLTWH(0, 0, 60, 40))
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 10, 30, 16),
            const Radius.circular(6),
          ),
        )
        ..fillType = PathFillType.evenOdd,
      Paint()..color = ink,
    )
    // A scrim: the whole canvas, directly and in a translucent layer.
    ..drawPaint(Paint()..color = ink)
    ..saveLayer(null, Paint()..color = const Color(0x80000000))
    ..drawRect(const Rect.fromLTWH(0, 0, 400, 400), Paint()..color = ink)
    ..restore();
  // And the parts' own light as a touch first draws it.
  hologramPrimeParts(canvas, ink);
  canvas.restore();
}

/// Paints [hologramPrimeShapes] at the canvas's own scale, in [color]. A
/// browser keeps a separate program for drawing on screen and for drawing
/// into an image, so the host paints this once on screen in its first frame,
/// over everything (a draw under the full-screen room is dropped unseen), in
/// the room's colour at the faintest alpha. Not exported.
class HologramShapePrimer extends CustomPainter {
  /// The primer in [color].
  const HologramShapePrimer(this.color);

  /// The colour it paints in.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      hologramPrimeShapes(canvas, 1, ink: color);

  @override
  bool shouldRepaint(HologramShapePrimer oldDelegate) =>
      oldDelegate.color != color;
}
