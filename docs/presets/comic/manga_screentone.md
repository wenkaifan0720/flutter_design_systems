# Manga screentone, a preset of Comic

Like manga: black on white, fine dots, brush lines, square panels and oval balloons.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## What it changes

- Pen: Technical → Brush
- Dot spacing: 9 px → 5 px
- Shadow: 100% → 50%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

```dart
// Manga screentone, a preset of Comic.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) =>
    mangaScreentone.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The Manga screentone.
const ComicPreset mangaScreentone = ComicPreset(
  name: 'Manga screentone',
  description: 'Black ink on white paper (its colours are its identity), fine dots, a brush line, square panels and oval balloons.',
  palette: RawNamedPalette(
    id: 'manga_screentone',
    label: 'Manga screentone',
    swatches: [
      Color(0xFF161616),
      Color(0xFFC8C8C8),
      Color(0xFF6E6E6E),
      Color(0xFFFFFFFF),
    ],
    darkSwatches: [
      Color(0xFFF2F2F2),
      Color(0xFFD9D9D9),
      Color(0xFF6E6E6E),
      Color(0xFF0E0E0E),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
    ),
  ),
  screen: const ComicDots(pitch: 5, radius: 1.2),
  pen: const ComicPen(kind: ComicPenKind.brush),
  print: const ComicPrint(depth: .5),
  components: base.components.copyWith(
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.oval),
      ),
    ),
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
