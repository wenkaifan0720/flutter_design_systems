# Soft shell, a preset of Terminal

Rounded frames, round brackets, a cursor like a bar and more space between lines.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Box lines: Light → Rounded
- Cursor: Block → Bar
- Line height: 24 px → 26 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// Soft shell, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) => softShell.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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
