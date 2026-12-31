# Daily strip, a preset of Comic

Thin lines, shade drawn with lines, a small shadow, small corners and compact controls.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## What it changes

- Corner radius: square → 4 px
- Outline: 2.5 px → 2 px
- Pen: technical → nib
- Dot spacing: 9 px → 5 px
- Shadow: 100% → 60%
- Focus: pop → ring

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

```dart
// Daily strip, a preset of Comic.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) => dailyStrip.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The Daily strip.
const ComicPreset dailyStrip = ComicPreset(
  name: 'Daily strip',
  description: 'A fine nib, line shading, a shallow print and a ring for focus, compact and small-cornered.',
  palette: RawNamedPalette(
    id: 'daily_strip',
    label: 'Daily strip',
    swatches: [
      Color(0xFFD4261C),
      Color(0xFFFFE066),
      Color(0xFF2E5596),
      Color(0xFFEDE8DA),
    ],
    darkSwatches: [
      Color(0xFFFF5A4E),
      Color(0xFFFFE066),
      Color(0xFF7FA8E0),
      Color(0xFF050F1C),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 2,
      medium: 3,
      large: 4,
    ),
    stroke: 2,
  ),
  density: ComicDensity.compact,
  pen: const ComicPen(kind: ComicPenKind.nib),
  screen: const ComicLines(pitch: 5),
  print: const ComicPrint(depth: .6),
  focusForm: ComicFocusForm.ring,
);

/// One of Comic's presets.
class ComicPreset {
  /// A preset called [name].
  const ComicPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its act, its captions, its group ink and its page, in light and dark mode.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: shapes, strokes, effects, type, density and motion. Where it names an ink
  /// (a plate, a focus ink) it takes it from the theme's colours.
  final ComicThemeData Function(ComicThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  ComicThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(ComicThemeData.fromPalette(palette ?? this.palette, brightness));
}
```
