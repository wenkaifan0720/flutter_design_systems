// Mainframe: a green screen. Heavy frames, a block cursor that holds still, 16-point letters on 24-point lines,
// shaded bars and a pulse for the spinner, a tube's glow and faint scanlines, and screens that cut rather than fade.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Mainframe.
const TermPreset mainframe = TermPreset(
  name: 'Mainframe',
  description: 'A green screen: heavy frames, a steady block cursor, bigger letters, a glowing tube and screens that cut.',
  palette: RawNamedPalette(
    id: 'mainframe',
    label: 'Mainframe',
    swatches: [Color(0xFF0D5A23), Color(0xFFF0F6EC)],
    darkSwatches: [Color(0xFF3BE070), Color(0xFF07120A)],
  ),
  style: _style,
);

TermThemeData _style(TermThemeData base) => base.copyWith(
  grid: const TermGrid(fontSize: 16, lineHeight: 24),
  box: TermBoxSet.heavy,
  cursor: const TermCursor(steady: true),
  spinner: TermSpinnerFrames.pulse,
  bars: TermBarGlyphs.shades,
  crt: TermCrt.subtle,
  // A press and a focus snap; a screen and a dialog cut.
  motion: TermMotion.standard.copyWith(
    press: (dampingRatio: 1, stiffness: 4000),
    move: (dampingRatio: 1, stiffness: 4000),
    reveal: (dampingRatio: 1, stiffness: 4000),
    screen: Duration.zero,
    surface: (dampingRatio: 1, stiffness: 12000),
  ),
);
