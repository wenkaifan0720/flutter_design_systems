# Mainframe, a preset of Terminal

A green screen: heavy frames, a steady block cursor, bigger letters, a glowing tube and screens that cut.

- Look: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Frame weight: 1 px → 2 px
- Letters: 15 px → 16 px
- Glow: 0% → 30%

## Its code

It runs as it is; give its theme to the `TermApp` of your app.

```dart
// Mainframe, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

TermThemeData themeFor(Brightness brightness) => mainframe.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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

/// One of Terminal's presets.
class TermPreset {
  /// A preset called [name].
  const TermPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its accent in light and dark mode, then the screen.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: the frames' box set, the
  /// brackets, the cursor, the spinner and bars, the grid's type and lines,
  /// control heights, room, tap floors, glyphs, the screen's glass and
  /// motion. It leaves the theme's colours as they are.
  final TermThemeData Function(TermThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  TermThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(TermThemeData.fromPalette(palette ?? this.palette, brightness));
}
```
