/// What the gauge, the heatmap and the scatter chart have in common: the
/// colours of the series, the hard shadow, and the keyboard focus.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import '../options.dart';
import '../surface.dart' show brutalPaintPattern;
import '../theme.dart';

/// The colour of the series at [index]: blue, pink, that of the most important
/// card, violet, the accent colour, and then from the first again. One that is
/// like another is darker or lighter.
Color brutalSeriesColor(BrutalColors c, int index) => RawPalette.seriesColor(
  [c.blue, c.pink, c.lead, c.violet, c.signal],
  index,
  on: [c.surface],
  ratio: 3,
);

/// Draws the theme's hard shadow for the shape [outline], [by] further away
/// than usual.
void paintBrutalShadow(
  Canvas canvas,
  Path outline,
  BrutalThemeData theme,
  TextDirection direction, {
  double by = 0,
}) {
  final shadow = theme.shadow;
  final offset = shadow.offset;
  if (offset == Offset.zero) return;
  final step = offset * ((offset.distance + by) / offset.distance);
  final path = outline.shift(
    direction == TextDirection.rtl ? Offset(-step.dx, step.dy) : step,
  );
  final color = shadow.color ?? theme.colors.foreground;
  final rule = theme.borderWidth > 0
      ? theme.borderWidth
      : BrutalMetrics.borderWidth;
  switch (shadow.fill) {
    case BrutalShadowFill.solid:
      canvas.drawPath(path, Paint()..color = color);
    case BrutalShadowFill.outline:
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rule
          ..color = color,
      );
    case BrutalShadowFill.hatched:
    case BrutalShadowFill.striped:
    case BrutalShadowFill.dotted:
      canvas
        ..save()
        ..clipPath(path);
      brutalPaintPattern(
        canvas,
        path.getBounds(),
        shadow,
        color,
        ruleWidth: rule,
      );
      canvas.restore();
  }
}

/// Draws the keyboard focus on a chart as the theme has it: a bar, an outline
/// or nothing.
class BrutalChartFocusPainter extends CustomPainter {
  /// A focus as in [style], in this [color].
  BrutalChartFocusPainter(this.style, this.color);

  /// How the focus looks.
  final BrutalFocusStyle style;

  /// The colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    switch (style.form) {
      case BrutalFocusForm.bar:
        final inner = box.deflate(style.gap);
        canvas.drawRect(
          Rect.fromLTRB(
            inner.left,
            inner.bottom - style.width,
            inner.right,
            inner.bottom,
          ),
          Paint()..color = color,
        );
      case BrutalFocusForm.outline:
        canvas.drawRect(
          box.deflate(style.width / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = style.width
            ..color = color,
        );
      case BrutalFocusForm.none:
        break;
    }
  }

  @override
  bool shouldRepaint(BrutalChartFocusPainter old) =>
      old.style != style || old.color != color;
}
