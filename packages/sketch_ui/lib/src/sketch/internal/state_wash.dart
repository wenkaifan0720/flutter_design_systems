/// The wash a pointer or a finger lays round a small control.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A [wash] in a circle [diameter] wide round [child]'s middle, where
/// Material's state layer stands: a pointer's or a finger's, under 3:1.
/// The keyboard's focus is never drawn here; it lives inside the part.
class SketchStateWash extends StatelessWidget {
  /// A wash round [child].
  const SketchStateWash({
    super.key,
    required this.wash,
    required this.child,
    this.diameter = SketchMetrics.stateWash,
  });

  /// The wash; null draws none.
  final Color? wash;

  /// The control.
  final Widget child;

  /// The wash's diameter.
  final double diameter;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _WashPainter(wash, diameter), child: child);
}

class _WashPainter extends CustomPainter {
  const _WashPainter(this.wash, this.diameter);

  final Color? wash;
  final double diameter;

  @override
  void paint(Canvas canvas, Size size) {
    final w = wash;
    if (w == null || w.a == 0) return;
    canvas.drawOval(
      Rect.fromCircle(center: size.center(Offset.zero), radius: diameter / 2),
      Paint()..color = w,
    );
  }

  @override
  bool shouldRepaint(_WashPainter old) =>
      old.wash != wash || old.diameter != diameter;
}
