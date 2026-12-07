/// The overlay a pointer or a finger lays round a small control.
library;

import 'package:flutter/widgets.dart';

import '../pencil.dart';
import '../theme.dart';

/// A [color] in a circle [diameter] wide round [child]'s middle, where
/// Material's state layer stands: a pointer's or a finger's, under 3:1.
/// The keyboard's focus is never drawn here; it lives inside the part.
class SketchStateLayer extends StatelessWidget {
  /// An overlay round [child].
  const SketchStateLayer({
    super.key,
    Color? color,
    @Deprecated('Use color. This was deprecated in sketch_ui 4.1.0.')
    Color? wash,
    required this.child,
    this.diameter,
  }) : color = color ?? wash;

  /// The overlay; null draws none.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in sketch_ui 4.1.0.')
  Color? get wash => color;

  /// The control.
  final Widget child;

  /// The overlay's diameter; [SketchMetrics.stateLayerSize] when null.
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return CustomPaint(
      painter: _WashPainter(
        color,
        diameter ?? theme.metrics.stateLayerSize,
        theme.effects.line,
      ),
      child: child,
    );
  }
}

/// The same as [SketchStateLayer].
@Deprecated('Use SketchStateLayer. This was deprecated in sketch_ui 4.1.0.')
class SketchStateWash extends SketchStateLayer {
  /// The same as [SketchStateLayer.new].
  const SketchStateWash({
    super.key,
    super.color,
    @Deprecated('Use color. This was deprecated in sketch_ui 4.1.0.')
    super.wash,
    required super.child,
    super.diameter,
  });
}

class _WashPainter extends CustomPainter {
  const _WashPainter(this.wash, this.diameter, this.roughness);

  final Color? wash;
  final double diameter;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final w = wash;
    if (w == null || w.a == 0) return;
    // Laid by hand, a little off round.
    canvas.drawPath(
      SketchPencil.disc(
        0x7761,
        Rect.fromCircle(center: size.center(Offset.zero), radius: diameter / 2),
        wobble: 1.2 * roughness,
      ),
      Paint()..color = w,
    );
  }

  @override
  bool shouldRepaint(_WashPainter old) =>
      old.wash != wash ||
      old.diameter != diameter ||
      old.roughness != roughness;
}
