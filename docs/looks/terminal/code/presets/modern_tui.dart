// Modern TUI: today's terminal apps. Buttons and toggle bands as blocks without brackets (the quiet one on the
// words' ink, faint), switches and chips in round brackets, a bar cursor that holds still, thin-line bars,
// two-line buttons, fields and toggle bands, and two cells of room in a pane.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Modern TUI.
const TermPreset modernTui = TermPreset(
  name: 'Modern TUI',
  description: "Today's terminal apps: block buttons without brackets, round switches and chips, a steady bar cursor and two-line controls.",
  palette: RawNamedPalette(
    id: 'modern_tui',
    label: 'Modern TUI',
    swatches: [Color(0xFF5B3CC4), Color(0xFFF5F3FB)],
    darkSwatches: [Color(0xFFB7A5FF), Color(0xFF12101C)],
  ),
  style: _style,
);

TermThemeData _style(TermThemeData base) {
  final control = TermStyle.from(minimumSize: Size(0, base.grid.lines(2)));
  return base.copyWith(
    brackets: const TermBracketSet(
      button: TermBrackets.none,
      toggle: TermBrackets.round,
      cell: TermBrackets.none,
    ),
    cursor: const TermCursor(shape: TermCursorShape.bar, steady: true),
    spinner: TermSpinnerFrames.dots,
    bars: const TermBarGlyphs(full: '━', empty: '─'),
    // The quiet button: a block in the words' ink, faint.
    buttonStyle: TermStyle.from(
      backgroundColor: base.foreground.withValues(alpha: 0.1),
      minimumSize: Size(0, base.grid.lines(2)),
    ),
    filledButtonStyle: control,
    textFieldStyle: control,
    selectStyle: control,
    toggleGroupStyle: control,
    paneStyle: TermStyle.from(padding: base.grid.cells(2)),
  );
}
