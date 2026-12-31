import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A turning spinner. With reduced motion it stands still.
class CivicSpinnerArc extends StatelessWidget {
  /// A spinner in [color].
  const CivicSpinnerArc({
    super.key,
    required this.size,
    required this.color,
    required this.ring,
    this.filled,
  });

  /// How much of the ring is filled, from 0 to 1, without turning; when null it
  /// turns.
  final double? filled;

  /// The size.
  final double size;

  /// The colour.
  final Color color;

  /// The colour of the ring behind it.
  final Color ring;

  @override
  Widget build(BuildContext context) {
    final still = filled != null || RawMotionPolicy.of(context).reduceMotion;
    return RepaintBoundary(
      child: RawLoopBuilder(
        time: const Duration(seconds: 1),
        across: size,
        running: !still,
        builder: (context, turn, _) => CustomPaint(
          size: Size.square(size),
          painter: _Arc(
            turn: still ? 0 : turn,
            color: color,
            ring: ring,
            filled: filled,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _Arc extends CustomPainter {
  _Arc({
    required this.turn,
    required this.color,
    required this.ring,
    required this.filled,
    required this.rtl,
  });

  final double turn;
  final Color color;
  final Color ring;
  final double? filled;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(2.0, size.shortestSide / 8);
    final box = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      box,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = ring,
    );
    // Clockwise, or the other way for a reader who reads right to left.
    final along = rtl ? -1.0 : 1.0;
    final share = filled;
    canvas.drawArc(
      box,
      share != null ? -math.pi / 2 : -math.pi / 2 + along * turn * 2 * math.pi,
      along * 2 * math.pi * (share?.clamp(0.0, 1.0) ?? 0.3),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Arc old) =>
      old.turn != turn ||
      old.color != color ||
      old.ring != ring ||
      old.filled != filled ||
      old.rtl != rtl;
}
