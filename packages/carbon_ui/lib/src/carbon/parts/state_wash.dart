/// The plate a pointer or a finger lays round a small control.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A [color] on a square plate [extent] across round [child]'s middle, where
/// Material's state layer stands: a pointer's or a finger's, under 3:1. The
/// keyboard's focus shows here too, as the same quiet plate: a small
/// control carries no rule.
typedef CarbonStateLayer = CarbonStateWash;

/// The same as [CarbonStateLayer], under its old name.
@Deprecated('Use CarbonStateLayer. This was deprecated in carbon_ui 0.2.1.')
class CarbonStateWash extends StatelessWidget {
  /// A plate round [child].
  const CarbonStateWash({
    super.key,
    Color? color,
    @Deprecated('Use color. This was deprecated in carbon_ui 0.2.1.')
    Color? wash,
    required this.child,
    this.extent,
    this.size,
  }) : color = color ?? wash;

  /// The overlay; null draws none.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in carbon_ui 0.2.1.')
  Color? get wash => color;

  /// The control.
  final Widget child;

  /// The plate's side; [CarbonMetrics.stateLayerSize] when null.
  final double? extent;

  /// The plate's size, for a control longer than it is tall (a switch);
  /// overrides [extent].
  final Size? size;

  @override
  Widget build(BuildContext context) {
    final side = extent ?? CarbonTheme.of(context).metrics.stateLayerSize;
    return CustomPaint(
      painter: _PlatePainter(color, size ?? Size.square(side)),
      child: child,
    );
  }
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.wash, this.plate);

  final Color? wash;
  final Size plate;

  @override
  void paint(Canvas canvas, Size size) {
    final w = wash;
    if (w == null || w.a == 0) return;
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: plate.width,
        height: plate.height,
      ),
      Paint()..color = w,
    );
  }

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.wash != wash || old.plate != plate;
}
