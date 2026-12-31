import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The turning ring that shows that something is loading.
class WeRing extends StatelessWidget {
  /// A ring.
  const WeRing({super.key, this.size = 16, this.color, this.weight = 0.0875});

  /// The width.
  final double size;

  /// The colour; that of the icons when null.
  final Color? color;

  /// The thickness of the line, as a share of [size].
  final double weight;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RawLoopBuilder(
      time: const Duration(seconds: 1),
      running: !rawReduceMotionOf(context),
      across: size,
      builder: (context, turn, _) => CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(
          turn,
          color ?? IconTheme.of(context).color ?? const Color(0xFF606060),
          weight,
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.clock, this.color, this.weight);

  final double clock;
  final Color color;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width * weight, box = Offset.zero & size;
    final ring = box.deflate(wide / 2);
    Color at(double share) => color.withValues(alpha: color.a * share);
    ui.Shader fall(double from, double to) => RawGradient.linear(
      Offset(0, size.height * 0.08),
      Offset(0, size.height * 0.95),
      [at(from), at(to)],
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = wide;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      // It begins with the bright end on the right.
      ..rotate((clock + 0.25) * 2 * math.pi)
      ..translate(-size.width / 2, -size.height / 2)
      // Down the left side it fades to three tenths, up the right one to
      // nothing.
      ..drawArc(
        ring,
        -math.pi / 2,
        -math.pi,
        false,
        line..shader = fall(1, 0.3),
      )
      ..drawArc(ring, -math.pi / 2, math.pi, false, line..shader = fall(0, 0.3))
      ..drawArc(
        Rect.fromCircle(center: ring.topCenter, radius: wide / 2),
        -math.pi / 2,
        math.pi,
        true,
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.clock != clock || old.color != color || old.weight != weight;
}
