// The arrow a tooltip's and a popover's bubble wears, painted on its edge.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../components/tooltip/arrow_placement.dart';

/// Paints the arrow of a tooltip or a popover, [height] tall, where [placement]
/// says. [line] is the colour of its border.
void fluent2PaintArrow(
  Canvas canvas,
  Size size, {
  required Fluent2ArrowPlacement placement,
  required Color fill,
  required double height,
  required double corner,
  Color? line,
}) {
  final half = height;
  final x = placement.offset
      .clamp(
        corner * 2 + half,
        math.max(corner * 2 + half, size.width - corner * 2 - half),
      )
      .toDouble();
  final path = Path();
  if (placement.isAbove) {
    final y = size.height - height;
    path
      ..moveTo(x - half, y - 1)
      ..lineTo(x + half, y - 1)
      ..lineTo(x, size.height)
      ..close();
  } else {
    path
      ..moveTo(x - half, height + 1)
      ..lineTo(x + half, height + 1)
      ..lineTo(x, 0)
      ..close();
  }
  canvas.drawPath(path, Paint()..color = fill);
  if (line == null || line.a == 0) return;
  // From the middle of the bubble's own line, inside the arrow's sides.
  final (edge, tip) = placement.isAbove
      ? (size.height - height - .5, size.height - .7)
      : (height + .5, .7);
  canvas.drawPath(
    Path()
      ..moveTo(x - half + .5, edge)
      ..lineTo(x, tip)
      ..lineTo(x + half - .5, edge),
    Paint()
      ..color = line
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke,
  );
}
