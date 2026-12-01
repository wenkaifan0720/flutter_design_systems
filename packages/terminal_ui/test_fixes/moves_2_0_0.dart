// 2.0.0: TermStyleOf is ui_core's RawStyleOf; a theme's stroke is its box set; a bracket painter's shape is its
// brackets.
import 'package:terminal_ui/terminal_parts.dart';

Color? ink(List<TermStyle?> layers) => TermStyleOf(layers, const {}).foreground;

TermThemeData heavy() => TermThemeData.dark(stroke: TermStroke.heavy);

TermThemeData light(TermThemeData theme) =>
    theme.copyWith(stroke: TermStroke.light);

double weight(TermThemeData theme) => theme.stroke == TermStroke.heavy ? 2 : 1;

TermBracketPainter round(TermGrid grid, Color color) => TermBracketPainter(
  grid: grid,
  color: color,
  stroke: 1,
  shape: TermBracketShape.round,
);

bool isRound(TermBracketPainter painter) =>
    painter.shape == TermBracketShape.round;
