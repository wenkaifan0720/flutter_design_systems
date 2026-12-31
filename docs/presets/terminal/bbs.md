# BBS, a preset of Terminal

Drawn with plain keyboard characters (ASCII): angle brackets, bars made of # and larger letters.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## What it changes

- Cursor: block → underline
- Text size: 15 px → 16 px
- Line height: 24 px → 22 px
- Box characters: lines → +

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// BBS, a preset of Terminal.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) => bbs.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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
