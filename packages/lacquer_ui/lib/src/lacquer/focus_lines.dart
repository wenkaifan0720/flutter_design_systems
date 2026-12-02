// Keyboard focus on a part that is not a plate: the brass end lines inside
// its ends, on the focus spring.
import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'paint.dart';
import 'spring_value.dart';

/// [child] with the brass end lines inside its ends while [focused].
class LacquerFocusLines extends StatelessWidget {
  /// Lines round [child] while [focused].
  const LacquerFocusLines({
    super.key,
    required this.focused,
    required this.child,
    this.inset = 0,
    this.reach = 1,
  });

  /// Whether keyboard focus is on the part.
  final bool focused;

  /// The part.
  final Widget child;

  /// How far inside the ends the lines stand.
  final double inset;

  /// How much of the part's height the lines run.
  final double reach;

  @override
  Widget build(BuildContext context) {
    final color = LacquerTheme.of(context).colors.accent;
    return LacquerSpringValue(
      value: focused ? 1 : 0,
      spring: LacquerMotion.of(context).focusSpring,
      spatial: false,
      child: child,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: _EndLines(color, t, inset, reach),
        child: child,
      ),
    );
  }
}

class _EndLines extends CustomPainter {
  const _EndLines(this.color, this.t, this.inset, this.reach);

  final Color color;
  final double t;
  final double inset;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    lacquerPaintEndLines(
      canvas,
      Offset.zero & size,
      color,
      t,
      inset: inset,
      reach: reach,
    );
  }

  @override
  bool shouldRepaint(_EndLines old) =>
      old.color != color ||
      old.t != t ||
      old.inset != inset ||
      old.reach != reach;
}
