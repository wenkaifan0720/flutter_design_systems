/// What Cyberdeck's gauge, heatmap and scatter share with its charts: the
/// series' inks, the HUD's dashed rules, the deck's brackets and the panel
/// a chart stands in.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

/// The inks a chart's series take in turn: the charts' set.
List<Color> cyberdeckSeriesInks(CyberdeckColors c) => [
  c.brightness == Brightness.dark ? c.fill : c.fillEdge,
  c.lineText,
  c.mark,
  c.info,
  c.success,
];

/// [s] as the theme's lettering sets its labels: in capitals where it
/// does, [locale]'s ([upperCaseFor]).
String cyberdeckLettered(CyberdeckThemeData theme, String s, Locale? locale) =>
    theme.textTheme.lettering.capitals ? upperCaseFor(s, locale) : s;

/// A HUD rule from [from] to [to]: dashes of 6 with gaps of 4.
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

/// The deck's brackets: a short arm along each side from each corner of
/// [r], all four alike.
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

/// The panel a chart stands in: the surface, edged in the rule.
Decoration cyberdeckChartPanel(CyberdeckThemeData theme) => ShapeDecoration(
  color: theme.colors.surface,
  shape: cyberdeckBorder(theme, RawCorner.medium).copyWith(
    side: BorderSide(color: theme.colors.rule, width: theme.stroke),
  ),
);

/// The chart labels' face: the mono at 11 in the muted text.
TextStyle cyberdeckChartLabels(CyberdeckThemeData theme) =>
    theme.textTheme.mono.copyWith(fontSize: 11, color: theme.colors.textMuted);

/// A picked reading in words on a block of the focus colour.
class CyberdeckReadoutBlock extends StatelessWidget {
  /// A block of [lines], one under the other.
  const CyberdeckReadoutBlock({super.key, required this.lines});

  /// What it reads.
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
