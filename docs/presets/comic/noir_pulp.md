# Noir pulp, a preset of Comic

Like an old crime comic: crossed lines for shade, heavy brush lines and deep shadows, on aged paper.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## What it changes

- Corner radius: 0 px → 2 px
- Outline: 2.5 px → 3 px
- Pen: Technical → Brush
- Dot spacing: 9 px → 7 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

```dart
// Noir pulp, a preset of Comic.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) => noirPulp.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The Noir pulp.
const ComicPreset noirPulp = ComicPreset(
  name: 'Noir pulp',
  description: 'Crosshatch, a heavy brush and a print thrown toward the start, off register, on aged paper.',
  palette: RawNamedPalette(
    id: 'noir_pulp',
    label: 'Noir pulp',
    swatches: [
      Color(0xFFB3261E),
      Color(0xFFE0B54A),
      Color(0xFF24211D),
      Color(0xFFE6DAC0),
    ],
    darkSwatches: [
      Color(0xFFE5483B),
      Color(0xFFE0B54A),
      Color(0xFF9C9488),
      Color(0xFF110E07),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 1,
      small: 1,
      medium: 2,
      large: 2,
    ),
  ),
  screen: const ComicCrosshatch(),
  pen: const ComicPen(kind: ComicPenKind.brush, weight: 3),
  print: ComicPrint(
    toward: AlignmentDirectional.bottomStart,
    plate: base.colors.primary,
    misregister: const Offset(1.5, -1),
  ),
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
