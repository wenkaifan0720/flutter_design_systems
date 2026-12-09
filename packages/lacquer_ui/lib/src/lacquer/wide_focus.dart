// Keyboard focus on a wide part (a list's row, a disclosure, a tree's row, a
// table's row, a carousel): the two brass end lines run most of its height
// and a hair wider than a key's, so two marks a row's width apart read at a
// glance. Still slim, still inside its ends, never round it.
import 'package:flutter/widgets.dart';

import 'paint.dart';
import 'spring_value.dart';
import 'theme.dart';

/// How much of a wide part's height its focus lines run.
const double lacquerWideLinesReach = 0.84;

/// How wide a wide part's focus lines are.
const double lacquerWideLinesStroke = 2;

/// Paints a wide part's focus lines, [t] how far they have risen.
class LacquerWideLines extends CustomPainter {
  /// Lines in [color], [inset] inside the part's ends.
  const LacquerWideLines(this.color, this.t, {this.inset = 5});

  /// The lines' colour.
  final Color color;

  /// How far they have risen, 0 to 1.
  final double t;

  /// How far inside the ends they stand.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintEndLines(
    canvas,
    Offset.zero & size,
    color,
    t,
    inset: inset,
    stroke: lacquerWideLinesStroke,
    reach: lacquerWideLinesReach,
  );

  @override
  bool shouldRepaint(LacquerWideLines old) =>
      old.color != color || old.t != t || old.inset != inset;
}

/// [child] with a wide part's focus lines inside its ends while [focused].
class LacquerWideFocusLines extends StatelessWidget {
  /// Lines inside [child]'s ends while [focused].
  const LacquerWideFocusLines({
    super.key,
    required this.focused,
    required this.child,
  });

  /// Whether keyboard focus is on the part.
  final bool focused;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = LacquerTheme.of(context).colors.accent;
    return LacquerSpringValue(
      value: focused ? 1 : 0,
      spring: LacquerMotion.of(context).focusSpring,
      spatial: false,
      child: child,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: LacquerWideLines(color, t, inset: 0),
        child: child,
      ),
    );
  }
}
