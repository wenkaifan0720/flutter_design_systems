import 'package:flutter/widgets.dart';

import 'glass.dart';

/// Shows where the keyboard is: a ring of the accent colour inside the edge of a shape, and a light one inside that, so that it is seen on every
/// page and also on glass of the same colour.
class Ring extends StatelessWidget {
  /// Draws it over [child], which has the [shape], where [shown].
  const Ring({
    super.key,
    required this.shown,
    this.shape = const GlassShape.capsule(),
    required this.child,
  });

  /// Whether the keyboard is here.
  final bool shown;

  /// The outline it follows.
  final GlassShape shape;

  /// What it lies on.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: shown
        ? RingPainter(GlassScope.accentOf(context), shape)
        : null,
    child: child,
  );
}

/// Draws a [Ring].
class RingPainter extends CustomPainter {
  /// Creates it.
  const RingPainter(this.accent, this.shape);

  /// The colour of the outer ring.
  final Color accent;

  /// The outline it follows.
  final GlassShape shape;

  /// How wide each of the two rings is, in points.
  static const width = 2.0;

  @override
  void paint(Canvas canvas, Size size) =>
      draw(canvas, shape.path(Offset.zero & size), accent);

  /// Draws both along the inside of [path].
  static void draw(Canvas canvas, Path path, Color accent) {
    final line = Paint()..style = PaintingStyle.stroke;
    canvas
      ..save()
      ..clipPath(path)
      // Half of each lies outside and is cut off.
      ..drawPath(
        path,
        line
          ..strokeWidth = 4 * width
          ..color = Color.lerp(accent, const Color(0xFFEEE9E4), .6)!,
      )
      ..drawPath(
        path,
        line
          ..strokeWidth = 2 * width
          ..color = accent,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(RingPainter old) =>
      old.accent != accent || old.shape != shape;
}
