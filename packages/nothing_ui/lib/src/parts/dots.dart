import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Nine dots of which one after the other is dark, for something that is
/// running. With reduced motion they stand still.
class NothingDotsAtWork extends StatelessWidget {
  /// Dots with the width [dot] and the space [gap].
  const NothingDotsAtWork({
    super.key,
    this.dot = 4,
    this.gap = 3,
    required this.color,
  });

  /// The width of a dot.
  final double dot;

  /// The space between two dots.
  final double gap;

  /// Their colour.
  final Color color;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RawLoopBuilder(
      time: const Duration(milliseconds: 1100),
      running: !rawReduceMotionOf(context),
      builder: (context, clock, _) => CustomPaint(
        size: Size.square(dot * 3 + gap * 2),
        painter: _DotsPainter(
          clock,
          dot,
          gap,
          color,
          still: rawReduceMotionOf(context),
          fromRight: Directionality.maybeOf(context) == TextDirection.rtl,
        ),
      ),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(
    this.clock,
    this.dot,
    this.gap,
    this.color, {
    required this.still,
    required this.fromRight,
  });

  final double clock;
  final double dot, gap;
  final Color color;
  final bool still, fromRight;

  // Full at three tenths of its turn, faint from seven tenths on.
  static double _shine(double t) => t < 0.3
      ? 0.2 + 0.8 * t / 0.3
      : t < 0.7
      ? 1 - 0.8 * (t - 0.3) / 0.4
      : 0.2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        final late = (row + column) * 0.09 / 1.1;
        final strength = still
            ? (row == column ? 1.0 : 0.3)
            : _shine((clock - late) % 1);
        final x = (fromRight ? 2 - column : column) * (dot + gap) + dot / 2;
        canvas.drawCircle(
          Offset(x, row * (dot + gap) + dot / 2),
          dot / 2,
          paint..color = color.withValues(alpha: color.a * strength),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.clock != clock ||
      old.color != color ||
      old.dot != dot ||
      old.gap != gap ||
      old.still != still ||
      old.fromRight != fromRight;
}
