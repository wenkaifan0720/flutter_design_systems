# Modern TUI, a preset of Terminal

Like today’s terminal apps: solid buttons without brackets, round switches and chips, and a cursor like a bar.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Cursor: block → bar

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// Modern TUI, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) => modernTui.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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
