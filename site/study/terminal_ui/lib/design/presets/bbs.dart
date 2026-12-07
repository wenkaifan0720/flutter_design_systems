// BBS: a dial-up board. ASCII frames and glyphs, buttons, toggles and chips in angle brackets, a line spinner, # bars,
// 16-point letters on 22-point lines and a steady underline cursor.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// BBS.
const TermPreset bbs = TermPreset(
  name: 'BBS',
  description: 'A dial-up board: ASCII frames and glyphs, angle brackets, a line spinner, # bars and bigger letters.',
  palette: RawNamedPalette(
    id: 'bbs',
    label: 'BBS',
    swatches: [Color(0xFF6B4100), Color(0xFFFFF3E3)],
    darkSwatches: [Color(0xFFFFB347), Color(0xFF140C04)],
  ),
  style: _style,
);

TermThemeData _style(TermThemeData base) => base.copyWith(
  box: TermBoxSet.ascii,
  brackets: const TermBracketSet(
    button: TermBrackets.angle,
    toggle: TermBrackets.angle,
    chip: TermBrackets.angle,
  ),
  spinner: TermSpinnerFrames.line,
  bars: TermBarGlyphs.ascii,
  grid: const TermGrid(fontSize: 16, lineHeight: 22),
  cursor: const TermCursor(shape: TermCursorShape.underline, steady: true),
  glyphs: const TermGlyphs(
    check: '+',
    cross: 'x',
    close: 'x',
    more: '~',
    dropdown: 'v',
    expanded: 'v',
    collapsed: '>',
    collapsedRtl: '<',
    chevronStart: '<',
    chevronEnd: '>',
    back: '<',
    forward: '>',
    up: '^',
    down: 'v',
    sortAscending: '^',
    sortDescending: 'v',
    filled: '*',
    hollow: 'o',
    dot: '.',
  ),
);
