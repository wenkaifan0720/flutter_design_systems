/// The colours and the hatching of a chart's series, for a chart of your own.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import '../pencil.dart';
import '../theme.dart';

/// The colour of series [index]: the accent colour first, then other colours of
/// the theme.
Color sketchSeriesColor(SketchColors c, int index) {
  final tones = [c.accent, c.info, c.success, c.danger, c.warning, c.textMuted];
  return RawPalette.seriesColor(tones, index, on: [c.surface], ratio: 3);
}

/// The angle of each series' lines, so that they differ without colour.
const sketchSeriesAngles = [
  math.pi / 4,
  -math.pi / 4,
  0.0,
  math.pi / 2,
  math.pi / 8,
  -3 * math.pi / 8,
];

/// Draws parallel lines over [rect] at [angle], [gap] apart.
void sketchSeriesHatch(
  Canvas canvas,
  Rect rect,
  double angle,
  Paint pen, {
  double gap = 5,
}) {
  final c = rect.center;
  final reach = rect.longestSide;
  canvas
    ..save()
    ..clipRect(rect)
    ..translate(c.dx, c.dy)
    ..rotate(angle);
  for (var x = -reach; x <= reach; x += gap) {
    canvas.drawLine(Offset(x, -reach), Offset(x, reach), pen);
  }
  canvas.restore();
}

/// A small box for a legend, filled with lines as its series.
class SketchSeriesSwatch extends CustomPainter {
  /// A box with lines in [color] at [angle].
  const SketchSeriesSwatch(this.color, this.angle, this.roughness);

  /// The colour of the series.
  final Color color;

  /// The angle of its lines.
  final double angle;

  /// How much the lines wobble.
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    sketchSeriesHatch(
      canvas,
      rect,
      angle,
      Paint()
        ..color = color
        ..strokeWidth = 1.2,
      gap: 3,
    );
    canvas.drawPath(
      SketchPencil.box(
        0x7377 ^ color.toARGB32(),
        rect.deflate(0.5),
        wobble: 0.5 * roughness,
        overshoot: 0,
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(SketchSeriesSwatch old) =>
      old.color != color || old.angle != angle || old.roughness != roughness;
}
