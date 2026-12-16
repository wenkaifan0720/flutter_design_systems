// Painting helpers shared by Streamline's three materials. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ink.dart';

export 'ink.dart' show Ink, InkPaint, Inking, Outline;

/// A soft shadow under [r].
void softShadow(
  Canvas c,
  RRect r, {
  double blur = 6,
  double dy = 2,
  double dx = 0,
  Color color = const Color(0x40000000),
}) => c.blurred(Outline.round(r.shift(Offset(dx, dy))), blur / 2, color);

/// A shadow cast inside [r] from its top edge (the part is set into a rim).
void innerShadowTop(Canvas c, RRect r, double depth, Color color) {
  if (depth <= 0) return;
  c.recess(r, r.shift(Offset(0, depth)), depth * 0.9, color);
}

/// A shadow cast inside [r] from every edge (a recess).
void innerShadowAll(
  Canvas c,
  RRect r,
  double blur,
  Color color, {
  double dy = 1,
}) => c.recess(r, r.shift(Offset(0, dy)).deflate(0.5), blur, color);

/// A plain fill.
Paint fill(Color color) => Paint()..color = color;

/// A top-to-foot gradient over [r].
Ink vgrad(Rect r, List<Color> colors, [List<double>? stops]) =>
    Ink.along(r.topCenter, r.bottomCenter, colors, stops);

/// A start-to-end gradient over [r], left to right.
Ink hgrad(Rect r, List<Color> colors, [List<double>? stops]) =>
    Ink.along(r.centerLeft, r.centerRight, colors, stops);

/// A radial gradient round [c].
Ink radial(
  Offset c,
  double radius,
  List<Color> colors, [
  List<double>? stops,
]) => Ink.round(c, Size.square(radius), colors, stops);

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
