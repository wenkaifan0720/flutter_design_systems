// Operator: a dense console for long shifts. Double-line frames, an underline cursor, 14-point letters on 22-point
// lines, the braille spinner and bars, one cell of room in a pane, and a 44-point floor for a finger.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Operator.
const TermPreset operator = TermPreset(
  name: 'Operator',
  description: 'A dense console: double-line frames, an underline cursor, small type on tight lines and a 44-point finger floor.',
  palette: RawNamedPalette(
    id: 'operator',
    label: 'Operator',
    swatches: [Color(0xFF1C4FA8), Color(0xFFF2F4F9)],
    darkSwatches: [Color(0xFF8AB2F8), Color(0xFF0C111C)],
  ),
  style: _style,
);

const TermGrid _grid = TermGrid(fontSize: 14, lineHeight: 22);

TermThemeData _style(TermThemeData base) {
  return base.copyWith(
    grid: _grid,
    box: TermBoxSet.doubled,
    cursor: TermCursor.underline,
    spinner: TermSpinnerFrames.braille,
    bars: TermBarGlyphs.braille,
    tapTargets: RawTapTargets(
      touch: Size.square(_grid.lines(2)),
      pointer: const Size.square(24),
    ),
    paneStyle: TermStyle.from(padding: _grid.cells(1)),
  );
}
