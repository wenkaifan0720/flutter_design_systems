// Phosphor: one glowing colour on a black tube, and in light mode the printer's paper with its green bars. Heavy
// frames, a block cursor that holds still, 16-point letters on 24-point lines, shaded bars, in dark mode a glow with
// fine scanlines, and screens that cut rather than fade. Nothing has a second hue: a state is a sign, a word or a block
// turned round.
import 'package:terminal_ui/terminal_ui.dart';

import 'preset.dart';

/// Phosphor.
const TermPreset phosphor = TermPreset(
  name: 'Phosphor',
  description:
      "One glowing colour on a black tube in dark mode, the printer's paper with green bars in light mode: heavy "
      'frames, bigger letters, a steady block cursor and no second hue anywhere.',
  palette: RawNamedPalette(
    id: 'phosphor',
    label: 'Amber',
    swatches: [Color(0xFF1C5A38), Color(0xFFDDECD6)],
    darkSwatches: [Color(0xFFFFB000), Color(0xFF140D02)],
  ),
  style: _style,
  colors: phosphorColors,
  palettes: [phosphorGreen],
);

/// The second tube: green, and in light mode a deeper green paper.
const RawNamedPalette phosphorGreen = RawNamedPalette(
  id: 'phosphor_green',
  label: 'Green',
  swatches: [Color(0xFF17452A), Color(0xFFC9E2C3)],
  darkSwatches: [Color(0xFF3BE070), Color(0xFF06120A)],
);

/// Phosphor's colours in amber, or in the green of [phosphorGreen]: one hue in three strengths, dim, plain and
/// bright, for all of a terminal's sixteen.
TermPalette phosphorColors(Brightness brightness, [String? palette]) =>
    switch ((palette, brightness)) {
      ('phosphor_green', Brightness.dark) => _tube(
        ground: const Color(0xFF06120A),
        dim: const Color(0xFF27A34F),
        ink: const Color(0xFF3BE070),
        bright: const Color(0xFFA9FFC0),
      ),
      ('phosphor_green', Brightness.light) => _tube(
        ground: const Color(0xFFC9E2C3),
        dim: const Color(0xFF2F5C3F),
        ink: const Color(0xFF17452A),
        bright: const Color(0xFF0A2616),
      ),
      (_, Brightness.dark) => _tube(
        ground: const Color(0xFF140D02),
        dim: const Color(0xFFBF8200),
        ink: const Color(0xFFFFB000),
        bright: const Color(0xFFFFDC8C),
      ),
      (_, Brightness.light) => _tube(
        ground: const Color(0xFFDDECD6),
        dim: const Color(0xFF43634F),
        ink: const Color(0xFF1E3A2B),
        bright: const Color(0xFF0B2416),
      ),
    };

TermPalette _tube({
  required Color ground,
  required Color dim,
  required Color ink,
  required Color bright,
}) => TermPalette(
  background: ground,
  foreground: ink,
  black: Color.lerp(ground, ink, .12)!,
  red: bright,
  green: ink,
  yellow: bright,
  blue: ink,
  magenta: ink,
  cyan: ink,
  white: ink,
  brightBlack: dim,
  brightRed: bright,
  brightGreen: bright,
  brightYellow: bright,
  brightBlue: bright,
  brightMagenta: dim,
  brightCyan: dim,
  brightWhite: bright,
);

TermThemeData _style(TermThemeData base) {
  final dark = base.brightness == Brightness.dark;
  // In light mode the green is printed on paler paper, one line in three.
  final paper = dark
      ? null
      : Color.lerp(base.background, const Color(0xFFFFFFFF), .62);
  return base.copyWith(
    background: paper,
    surface: paper,
    pagePattern: dark ? null : TermPagePattern(color: base.background, gap: 2),
    grid: const TermGrid(fontSize: 16, lineHeight: 24),
    box: TermBoxSet.heavy,
    cursor: const TermCursor(steady: true),
    spinner: TermSpinnerFrames.pulse,
    bars: TermBarGlyphs.shades,
    crt: dark
        ? const TermCrt(glow: .2, glowRadius: 4, scanlines: .14, vignette: .12)
        : const TermCrt(),
    // A press and a focus snap; a screen and a dialog cut.
    motion: TermMotion.standard.copyWith(
      press: (dampingRatio: 1, stiffness: 4000),
      move: (dampingRatio: 1, stiffness: 4000),
      reveal: (dampingRatio: 1, stiffness: 4000),
      screen: Duration.zero,
      surface: (dampingRatio: 1, stiffness: 12000),
    ),
  );
}
