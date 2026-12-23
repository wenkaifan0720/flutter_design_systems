import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'motion.dart';

/// What a pointer lays on glass that presses, and what a mouse's press makes of it: see [GlassMotion.shade].
class PointerShade extends StatelessWidget {
  /// Lies under [child].
  const PointerShade({
    super.key,
    required this.over,
    required this.path,
    required this.color,
    this.held,
    required this.child,
  });

  /// 1 while a pointer is over the part, else 0.
  final Animation<double> over;

  /// What it fills, on a part of one size.
  final Path Function(Size size) path;

  /// All of it.
  final Color color;

  /// Of several parts on one piece of glass, whether this is the one pressed. Null for a part that is the whole glass.
  final bool? held;

  /// What is on the part.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ShadePainter(over, GlassMotion.of(context), path, color, held),
    child: child,
  );
}

class _ShadePainter extends CustomPainter {
  _ShadePainter(this.over, this.motion, this.path, this.color, this.held)
    : super(repaint: Listenable.merge([over, motion]));

  final Animation<double> over;
  final GlassMotion? motion;
  final Path Function(Size size) path;
  final Color color;
  final bool? held;

  @override
  void paint(Canvas canvas, Size size) {
    final motion = held ?? true ? this.motion : null;
    final (:share, :gap) =
        motion?.shade(over.value) ?? (share: over.value, gap: 0.0);
    if (share <= 0) return;
    Color left(double r) => color.withValues(
      alpha: color.a * share * (1 - gap * math.exp(-r * r / 2)),
    );
    final paint = Paint();
    if (gap == 0) {
      paint.color = left(0);
    } else {
      final pose = motion!.pose;
      paint.shader = ui.Gradient.radial(
        size.center(held == null ? pose.finger : Offset.zero),
        3 * pose.spread,
        [for (var i = 0; i <= 12; i++) left(i / 4)],
        [for (var i = 0; i <= 12; i++) i / 12],
      );
    }
    canvas.drawPath(path(size), paint);
  }

  @override
  bool shouldRepaint(_ShadePainter old) =>
      old.over != over ||
      old.motion != motion ||
      old.color != color ||
      old.held != held;
}
