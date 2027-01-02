import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';

/// Covers [area] of [canvas] with a black dot on every second pixel of [unit], but
/// not on the first.
void win95Dim(Canvas canvas, Rect area, double unit) {
  const dot = Color(0xFF000000), clear = Color(0x00000000);
  final paint = Paint()..isAntiAlias = false;
  final rows = (area.height / unit).ceil();
  for (final odd in const [0, 1]) {
    final lines = Path();
    for (var j = odd; j < rows; j += 2) {
      final top = area.top + j * unit;
      lines.addRect(Rect.fromLTRB(area.left, top, area.right, top + unit));
    }
    final start = area.left + (1 - odd) * unit;
    paint.shader = ui.Gradient.linear(
      Offset(start, 0),
      Offset(start + 2 * unit, 0),
      const [dot, dot, clear, clear],
      const [0, .5, .5, 1],
      TileMode.repeated,
    );
    canvas.drawPath(lines, paint);
  }
}

/// What lies over a page behind a sheet: a black dot on every second pixel.
class Win95Dim extends StatelessWidget {
  /// Dims the page while [animation] is above 0.
  const Win95Dim({super.key, required this.animation});

  /// From 0, when nothing of it shows, to 1.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, dots) =>
          Visibility(visible: animation.value > 0, child: dots!),
      child: SizedBox.expand(
        child: Win95Paint(
          painter: (canvas) => win95Dim(
            canvas.canvas,
            canvas.origin &
                Size(
                  Win95Grid.of(context).size(canvas.width),
                  Win95Grid.of(context).size(canvas.height),
                ),
            canvas.grid.unit,
          ),
        ),
      ),
    ),
  );
}
