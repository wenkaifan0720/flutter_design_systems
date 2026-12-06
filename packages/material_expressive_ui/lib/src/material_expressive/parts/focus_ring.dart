/// The focus ring's outline, shared by every part that draws one: an
/// `ExpressivePressable` under keyboard focus, and the slider's handle,
/// which is no pressable.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shape.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../styling.dart';

/// Strokes the focus ring, [thickness] wide in [color], round [shape] laid
/// on [rect]: [offset] out from its edge (the stroke's centre that plus
/// half the stroke), concentric with a rounded rectangle
/// (each corner's radius grown by the same, a square corner kept square),
/// the shape's own outline grown outward otherwise.
///
/// [inward] (rows stacked flush, as Material's web list items do) draws it
/// inside [rect] instead, as Compose 1.5.0's inset focus ring
/// (material3-ripple's `RippleDefaults.InsetFocusRingThemeConfiguration`):
/// [color] [expressiveInsetRingOuterWidth] wide on the part's edge, over a [halo]
/// (`onSecondary`) [expressiveInsetRingInnerWidth] wide from [expressiveInsetRingInnerInset] in, so a
/// band of each shows, concentric with the part's corners. A neighbour
/// painted after it can never cover it, and the halo keeps it apart from a
/// container of its own colour (a selected segment in `primary`). [thickness]
/// over [ExpressiveFocusRing.thickness] scales both strokes and the inset,
/// as Compose's grow with the ring.
void expressivePaintFocusRing(
  Canvas canvas,
  Rect rect,
  OutlinedBorder shape, {
  required Color color,
  required double thickness,
  required double offset,
  TextDirection? textDirection,
  bool inward = false,
  Color? halo,
}) {
  if (inward) {
    final k = thickness / ExpressiveFocusRing.thickness;
    if (halo != null) {
      _strokeAround(
        canvas,
        rect,
        shape,
        out:
            -(expressiveInsetRingInnerInset +
                expressiveInsetRingInnerWidth / 2) *
            k,
        width: expressiveInsetRingInnerWidth * k,
        color: halo,
        textDirection: textDirection,
      );
    }
    _strokeAround(
      canvas,
      rect,
      shape,
      out: -expressiveInsetRingOuterWidth / 2 * k,
      width: expressiveInsetRingOuterWidth * k,
      color: color,
      textDirection: textDirection,
    );
    return;
  }
  _strokeAround(
    canvas,
    rect,
    shape,
    out: offset + thickness / 2,
    width: thickness,
    color: color,
    textDirection: textDirection,
  );
}

/// Compose's inset ring's outer stroke: 2dp, on the edge
/// (`InsetRing(outerStrokeInset = 0.dp, outerStrokeWidth = 2.dp, …)`).
const double expressiveInsetRingOuterWidth = 2;

/// How far in the inset ring's inner stroke starts: 1dp
/// (`innerStrokeInset = 1.dp`), under the outer one.
const double expressiveInsetRingInnerInset = 1;

/// The inset ring's inner stroke: 3dp (`innerStrokeWidth = 3.dp`), of
/// which the 2dp past the outer stroke show.
const double expressiveInsetRingInnerWidth = 3;

/// Strokes [width] in [color] concentric with [shape] on [rect], its
/// centre [out] from the edge (negative: inside).
void _strokeAround(
  Canvas canvas,
  Rect rect,
  OutlinedBorder shape, {
  required double out,
  required double width,
  required Color color,
  TextDirection? textDirection,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color
    ..isAntiAlias = true;
  while (shape is ExpressiveContentBorder) {
    shape = shape.outline;
  }
  final corners = switch (shape) {
    ExpressiveCornerBorder() =>
      shape.radiiOn(rect, textDirection).toRRect(rect),
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(textDirection).toRRect(rect).scaleRadii(),
    _ => null,
  };
  if (corners != null) {
    Radius grow(Radius c) => c == Radius.zero
        ? Radius.zero
        : Radius.elliptical(math.max(0, c.x + out), math.max(0, c.y + out));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        rect.inflate(out),
        topLeft: grow(corners.tlRadius),
        topRight: grow(corners.trRadius),
        bottomRight: grow(corners.brRadius),
        bottomLeft: grow(corners.blRadius),
      ),
      paint,
    );
    return;
  }
  canvas.drawPath(
    shape.getOuterPath(rect.inflate(out), textDirection: textDirection),
    paint,
  );
}
