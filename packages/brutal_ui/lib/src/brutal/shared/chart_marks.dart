/// What Brutal's gauge, heatmap and scatter draw alike: the series' block
/// colours, the theme's hard shadow under a mark, and the keyboard's focus
/// mark on a chart.
library;

import 'package:flutter/widgets.dart';

import '../options.dart';
import '../surface.dart' show brutalPaintPattern;
import '../theme.dart';

/// The [index]th series' block colour: blue, pink, violet, then the lead
/// block's colour, round again.
Color brutalSeriesColor(BrutalColors c, int index) =>
    [c.blue, c.pink, c.violet, c.lead][index % 4];

/// Paints the theme's hard shadow under [outline]: [outline] moved by the
/// shadow's offset (its x toward the end side, so to the left right to
/// left) and [by] further the same way, solid, an outline or in its
/// pattern, as the theme casts it.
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

/// The keyboard's focus mark on a chart: the theme's focus bar along its
/// inside lower edge, its outline round it, or none
/// ([BrutalThemeData.focusStyle]), in [color].
class BrutalChartFocusPainter extends CustomPainter {
  /// A focus mark of [style] in [color].
  BrutalChartFocusPainter(this.style, this.color);

  /// The theme's focus mark.
  final BrutalFocusStyle style;

  /// Its colour.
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
