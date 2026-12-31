# Studio press, a preset of Comic

Shade in fine dots, light lines, balloons like clouds, and a main button whose colour is printed slightly beside its outline.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## What it changes

- Corner radius: 0 px → 8 px
- Outline: 2.5 px → 2 px
- Control size: Standard → A little closer

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

```dart
// Studio press, a preset of Comic.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) => studioPress.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The Studio press.
const ComicPreset studioPress = ComicPreset(
  name: 'Studio press',
  description: "Stipple, a light pen, the main button's colour printed a touch off register, cloud balloons and roomy rows.",
  palette: RawNamedPalette(
    id: 'studio_press',
    label: 'Studio press',
    swatches: [
      Color(0xFF6B3FD8),
      Color(0xFFFFC94D),
      Color(0xFFE0457B),
      Color(0xFFF7F2E8),
    ],
    darkSwatches: [
      Color(0xFFA98BFF),
      Color(0xFFFFC94D),
      Color(0xFFFF8FB8),
      Color(0xFF1A080F),
    ],
  ),
  style: _style,
);

ComicThemeData _style(ComicThemeData base) => base.copyWith(
  shapeScheme: comicShapeScheme.copyWith(
    corners: comicShapeScheme.corners.copyWith(
      extraSmall: 4,
      small: 4,
      medium: 6,
      large: 8,
    ),
  ),
  density: ComicDensity.comfortable,
  pen: const ComicPen(weight: 2),
  screen: const ComicStipple(radius: 1.3),
  print: ComicPrint(
    plate: base.colors.primary,
    misregister: const Offset(-1, 1),
    focusColor: base.colors.shade,
  ),
  components: base.components.copyWith(
    filledButtonStyle: const ComicStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 28)),
    ),
    cardStyle: const ComicStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
    ),
    balloonStyle: const ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(form: ComicBalloonForm.cloud),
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
