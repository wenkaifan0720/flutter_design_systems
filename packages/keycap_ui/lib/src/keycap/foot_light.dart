/// Keyboard focus on a well (a chart's, a picker's): the light spilling
/// from under its foot, deepest along the front, with no line round it
/// (Keycap's backlight). Not exported.
library;

import 'package:flutter/widgets.dart';

/// Paints the light from under a focused well of [outline]'s shape.
class KeycapFootLight extends CustomPainter {
  /// The light in [color] round [outline], laid out for [direction].
  KeycapFootLight({
    required this.color,
    required this.outline,
    required this.direction,
  });

  /// The light's colour, deepest along the front.
  final Color color;

  /// The well's shape.
  final OutlinedBorder outline;

  /// The reading direction the outline is laid out in.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = Offset.zero & size;
    canvas
      ..drawPath(
        outline.getOuterPath(foot.inflate(1.5), textDirection: direction),
        Paint()
          ..color = color.withValues(alpha: color.a * 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        outline.getOuterPath(
          foot.shift(const Offset(0, 2.5)).inflate(1),
          textDirection: direction,
        ),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
  }

  @override
  bool shouldRepaint(KeycapFootLight old) =>
      old.color != color ||
      old.outline != outline ||
      old.direction != direction;
}
