// Painting helpers shared by Streamline's three materials. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show paintSoftShadow;

import 'ink.dart';

export 'ink.dart' show Ink, StreamlinePaint, Inking, Outline;

/// Draws a soft shadow under [r]. [under] is what is drawn over it next, where
/// the shadow can be left out.
void softShadow(
  Canvas c,
  RRect r, {
  double blur = 6,
  double dy = 2,
  double dx = 0,
  Color color = const Color(0x40000000),
  RRect? under,
}) => c.blurred(
  Outline.round(r.shift(Offset(dx, dy))),
  blur / 2,
  color,
  under: under,
);

/// Draws a shadow inside [r] from its top edge.
void innerShadowTop(Canvas c, RRect r, double depth, Color color) {
  if (depth <= 0) return;
  c.recess(r, r.shift(Offset(0, depth)), depth * 0.9, color);
}

/// Draws a shadow inside [r] from every edge, as in a recess.
void innerShadowAll(
  Canvas c,
  RRect r,
  double blur,
  Color color, {
  double dy = 1,
}) => c.recess(r, r.shift(Offset(0, dy)).deflate(0.5), blur, color);

/// Draws the shadow or the glow of any shape: [path] gives its outline in [box].
///
/// The shadow is worked out once for each [kind] and size of box.
void softShape(
  Canvas c,
  Object kind,
  Rect box,
  Path Function(Rect box) path, {
  required double sigma,
  required Color color,
}) => paintSoftShadow(
  c,
  RRect.fromRectAndRadius(box, Radius.zero),
  shape: _Free(kind, path),
  sigma: sigma,
  color: color,
);

class _Free extends ShapeBorder {
  const _Free(this.kind, this.path);

  final Object kind;
  final Path Function(Rect box) path;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is _Free && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;
}

/// A paint of one [color].
Paint fill(Color color) => Paint()..color = color;

/// A gradient over [r] from top to bottom.
Ink vgrad(Rect r, List<Color> colors, [List<double>? stops]) =>
    Ink.along(r.topCenter, r.bottomCenter, colors, stops);

/// A gradient over [r] from left to right.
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

/// [c] with its opacity multiplied by [a].
Color withA(Color c, double a) =>
    c.withValues(alpha: (c.a * a).clamp(0.0, 1.0));

/// [c] mixed with white by [t].
Color lighten(Color c, double t) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;

/// [c] mixed with black by [t].
Color darken(Color c, double t) => Color.lerp(c, const Color(0xFF000000), t)!;
