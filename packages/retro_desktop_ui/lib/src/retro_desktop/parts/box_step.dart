/// The bevel's step round a square box, drawn without an outline.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes.dart';

/// Whether [shape] is a box with square corners, as every part's is unless an
/// app cuts them.
bool retroDesktopIsBox(OutlinedBorder shape) =>
    shape is RetroDesktopBorder &&
    shape.cut == 0 &&
    (shape.cuts == BorderRadius.zero ||
        shape.cuts == BorderRadiusDirectional.zero);

/// One step of a bevel, as `retroDesktopBevelStep` draws it, round a square
/// box: the band between [outer] and [inner], [light] along its top and the
/// side the light stands on (the right one when [litFromRight]), [shade] along
/// the other two.
///
/// The band is four boxes. Clipped as one outline with a hole, the web's
/// engine draws a picture of it first, again in every frame of a scroll.
void retroDesktopBoxStep(
  Canvas canvas,
  Rect outer,
  Rect inner, {
  required bool litFromRight,
  required Color light,
  required Color shade,
}) {
  if (outer.isEmpty) return;
  // Where the band closes over the box (a box thinner than its two sides),
  // the light's sides come first.
  final top = math.min(inner.top, outer.bottom);
  final foot = math.max(inner.bottom, top);
  final lit = Paint()..color = light, dark = Paint()..color = shade;
  void box(double left, double top, double right, double bottom, Paint paint) {
    if (left < right && top < bottom) {
      canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
    }
  }

  box(outer.left, outer.top, outer.right, top, lit);
  if (litFromRight) {
    final from = math.max(inner.right, outer.left);
    final far = math.min(inner.left, from);
    box(from, top, outer.right, outer.bottom, lit);
    box(outer.left, foot, from, outer.bottom, dark);
    box(outer.left, top, far, foot, dark);
  } else {
    final from = math.min(inner.left, outer.right);
    final far = math.max(inner.right, from);
    box(outer.left, top, from, outer.bottom, lit);
    box(from, foot, outer.right, outer.bottom, dark);
    box(far, top, outer.right, foot, dark);
  }
}
