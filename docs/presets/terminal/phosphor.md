# Phosphor, a preset of Terminal

Like an old monitor: one glowing colour on black in dark mode, and printer paper with green stripes in light mode.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Box lines: Light → Heavy
- Text size: 15 px → 16 px
- Tube: Off → Subtle in dark mode

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// Phosphor, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) => phosphor.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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

/// One of Terminal's presets.
class TermPreset {
  /// A preset called [name].
  const TermPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
    this.colors,
    this.palettes = const [],
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its accent in light and dark mode, then the screen.
  final RawNamedPalette palette;

  /// All eighteen colours of its screen, where [palette]'s accent on
  /// Terminal's own isn't enough; null is that. A name asks for one of
  /// [palettes].
  final TermPalette Function(Brightness brightness, [String? palette])? colors;

  /// The palettes drawn for it, beside its own: they stand in place of the
  /// look's.
  final List<RawNamedPalette> palettes;

  /// Its style over a theme in any palette: the frames' box set, the
  /// brackets, the cursor, the spinner and bars, the grid's type and lines,
  /// control heights, room, tap floors, glyphs, the screen's glass and
  /// motion. It leaves the theme's colours as they are.
  final TermThemeData Function(TermThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  TermThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(
        colors == null
            ? TermThemeData.fromPalette(palette ?? this.palette, brightness)
            : TermThemeData.from(
                colors!(brightness, palette?.id),
                brightness: brightness,
              ),
      );
}
```
