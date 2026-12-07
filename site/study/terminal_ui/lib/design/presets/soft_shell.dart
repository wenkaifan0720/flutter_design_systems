// Soft shell: a friendly shell. Rounded frames, buttons and toggles in round brackets, a blinking bar cursor, dots for
// the spinner and the bars, airy 26-point lines, two cells of room in a pane and two-line buttons and fields.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Soft shell.
const TermPreset softShell = TermPreset(
  name: 'Soft shell',
  description: 'A friendly shell: rounded frames, round brackets, a bar cursor, airy lines and two-line controls.',
  palette: RawNamedPalette(
    id: 'soft_shell',
    label: 'Soft shell',
    swatches: [Color(0xFF9A2A7C), Color(0xFFFBF3F8)],
    darkSwatches: [Color(0xFFF09AD6), Color(0xFF1D1420)],
  ),
  style: _style,
);

const TermGrid _grid = TermGrid(fontSize: 15, lineHeight: 26);

TermThemeData _style(TermThemeData base) {
  final control = TermStyle.from(minimumSize: Size(0, _grid.lines(2)));
  return base.copyWith(
    grid: _grid,
    box: TermBoxSet.rounded,
    brackets: const TermBracketSet(
      button: TermBrackets.round,
      toggle: TermBrackets.round,
      cell: TermBrackets.round,
    ),
    cursor: TermCursor.bar,
    spinner: TermSpinnerFrames.dots,
    bars: TermBarGlyphs.dots,
    buttonStyle: control,
    filledButtonStyle: control,
    textFieldStyle: control,
    selectStyle: control,
    paneStyle: TermStyle.from(padding: _grid.cells(2)),
  );
}
