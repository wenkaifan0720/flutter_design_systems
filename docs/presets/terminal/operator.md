# Operator, a preset of Terminal

For a lot of information on a page: double frames, small letters, little space between lines and an underline as the cursor.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Box lines: single → double
- Cursor: block → underline
- Text size: 15 px → 14 px
- Line height: 24 px → 22 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// Operator, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) => operator.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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
