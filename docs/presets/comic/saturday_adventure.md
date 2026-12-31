# Saturday adventure, a preset of Comic

Thick marker lines, flat colours, a deep shadow straight down, jagged balloons and hand-lettered titles.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## What it changes

- Corner radius: square → 16 px
- Outline: 2.5 px → 3.5 px
- Pen: technical → marker
- Shadow: 100% → 140%
- Title typeface: Bangers → Shantell Sans

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

```dart
// Saturday adventure, a preset of Comic.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) =>
    saturdayAdventure.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The Saturday adventure.
const ComicPreset saturdayAdventure = ComicPreset(
  name: 'Saturday adventure',
  description: 'A fat marker, flat colour, a deep print straight down, rounder corners, jagged balloons and hand-lettered titles.',
  palette: RawNamedPalette(
    id: 'saturday_adventure',
    label: 'Saturday adventure',
    swatches: [
      Color(0xFF0A6FB0),
      Color(0xFFFFD23F),
      Color(0xFF0E7C66),
      Color(0xFFE3F1F6),
    ],
    darkSwatches: [
      Color(0xFF3FB5F0),
      Color(0xFFFFD23F),
      Color(0xFF4FD1B5),
      Color(0xFF00110D),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 6,
      small: 8,
      medium: 12,
      large: 16,
    ),
    stroke: 3.5,
  ),
  typeface: const ComicTypeface(display: ComicTypeface.shantellSans),
  pen: const ComicPen(kind: ComicPenKind.marker),
  screen: ComicScreen.flat,
  print: const ComicPrint(
    toward: AlignmentDirectional.bottomCenter,
    depth: 1.4,
  ),
  components: base.components.copyWith(
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.jagged),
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
