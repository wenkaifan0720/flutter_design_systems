/// What the gauge, the heatmap and the scatter chart share with the other
/// charts.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

/// The colours of [count] series, in their order.
List<Color> cyberdeckSeriesInks(CyberdeckColors c, int count) {
  final inks = [
    c.brightness == Brightness.dark ? c.fill : c.fillEdge,
    c.lineText,
    c.mark,
    c.info,
    c.success,
  ];
  return [
    for (var i = 0; i < count; i++)
      RawPalette.seriesColor(inks, i, on: [c.surface], ratio: 3),
  ];
}

/// [s] as a label is written: in the capitals of [locale], if the theme has
/// them.
String cyberdeckLettered(CyberdeckThemeData theme, String s, Locale? locale) =>
    theme.textTheme.lettering.capitals ? upperCaseFor(s, locale) : s;

/// Paints a dashed line from [from] to [to].
void paintCyberdeckDashed(Canvas canvas, Offset from, Offset to, Paint paint) {
  final length = (to - from).distance;
  if (length <= 0) return;
  final step = (to - from) / length;
  for (var d = 0.0; d < length; d += 10) {
    canvas.drawLine(
      from + step * d,
      from + step * math.min(d + 6, length),
      paint,
    );
  }
}

/// Paints a bracket at each corner of [r].
void paintCyberdeckBrackets(Canvas canvas, Rect r, Color color) {
  final arm = math.min(6.0, r.shortestSide / 3);
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  for (final (corner, dx, dy) in [
    (r.topLeft, 1.0, 1.0),
    (r.topRight, -1.0, 1.0),
    (r.bottomLeft, 1.0, -1.0),
    (r.bottomRight, -1.0, -1.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(corner.dx + dx * arm, corner.dy)
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(corner.dx, corner.dy + dy * arm),
      paint,
    );
  }
}

/// The panel behind a chart.
Decoration cyberdeckChartPanel(CyberdeckThemeData theme) => ShapeDecoration(
  color: theme.colors.surface,
  shape: cyberdeckBorder(theme, RawCorner.medium).copyWith(
    side: BorderSide(color: theme.colors.rule, width: theme.stroke),
  ),
);

/// The text style of a chart's labels.
TextStyle cyberdeckChartLabels(CyberdeckThemeData theme) =>
    theme.textTheme.mono.copyWith(fontSize: 11, color: theme.colors.textMuted);

/// The value of the chosen point of a chart.
class CyberdeckReadoutBlock extends StatelessWidget {
  /// A box with [lines] below each other.
  const CyberdeckReadoutBlock({super.key, required this.lines});

  /// The lines of text.
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: ColoredBox(
          color: theme.colors.focus,
          child: Padding(
            padding: const EdgeInsets.all(CyberdeckSpacing.tight),
            child: Text(
              [
                for (final l in lines)
                  cyberdeckLettered(
                    theme,
                    l,
                    Localizations.maybeLocaleOf(context),
                  ),
              ].join('\n'),
              style: cyberdeckChartLabels(theme)
                  .copyWith(color: theme.colors.onFocus),
            ),
          ),
        ),
      ),
    );
  }
}
