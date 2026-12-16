// Painting helpers shared by Streamline's three materials. Internal.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A soft shadow under [r].
void softShadow(
  Canvas c,
  RRect r, {
  double blur = 6,
  double dy = 2,
  double dx = 0,
  Color color = const Color(0x40000000),
}) {
  if (color.a == 0) return;
  c.drawRRect(
    r.shift(Offset(dx, dy)),
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
  );
}

/// A shadow cast inside [r] from its top edge (the part is set into a rim).
void innerShadowTop(Canvas c, RRect r, double depth, Color color) {
  if (depth <= 0) return;
  c.save();
  c.clipRRect(r);
  final ring = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(r.outerRect.inflate(depth * 4))
    ..addRRect(r.shift(Offset(0, depth)));
  c.drawPath(
    ring,
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * 0.9),
  );
  c.restore();
}

/// A shadow cast inside [r] from every edge (a recess).
void innerShadowAll(
  Canvas c,
  RRect r,
  double blur,
  Color color, {
  double dy = 1,
}) {
  c.save();
  c.clipRRect(r);
  final ring = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(r.outerRect.inflate(blur * 4))
    ..addRRect(r.shift(Offset(0, dy)).deflate(0.5));
  c.drawPath(
    ring,
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  );
  c.restore();
}

/// A plain fill.
Paint fill(Color color) => Paint()..color = color;

/// A top-to-foot gradient over [r].
Paint vgrad(Rect r, List<Color> colors, [List<double>? stops]) => Paint()
  ..shader = ui.Gradient.linear(
    r.topCenter,
    r.bottomCenter,
    colors,
    stops ?? _even(colors.length),
  );

List<double>? _even(int n) =>
    n <= 2 ? null : [for (var i = 0; i < n; i++) i / (n - 1)];

/// A radial gradient round [c].
Paint radial(
  Offset c,
  double radius,
  List<Color> colors, [
  List<double>? stops,
]) => Paint()
  ..shader = ui.Gradient.radial(
    c,
    radius,
    colors,
    stops ?? _even(colors.length),
  );

/// [r] with fully round ends.
RRect stadium(Rect r) =>
    RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide / 2));

/// [r] with corners of [radius], at most half its shorter side.
RRect rr(Rect r, double radius) => RRect.fromRectAndRadius(
  r,
  Radius.circular(math.min(radius, r.shortestSide / 2)),
);

/// [c] with its alpha scaled by [a].
Color withA(Color c, double a) =>
    c.withValues(alpha: (c.a * a).clamp(0.0, 1.0));

/// [c] toward white by [t].
Color lighten(Color c, double t) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;

/// [c] toward black by [t].
Color darken(Color c, double t) => Color.lerp(c, const Color(0xFF000000), t)!;
