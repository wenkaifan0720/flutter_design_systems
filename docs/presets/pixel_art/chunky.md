# Chunky, a preset of Pixel

Pixels half as large again: lines, letters, icons and gaps all grow with them.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## What it changes

- Pixel: 2 px → 3 px

## Its code

It runs as it is; in an app of your own, give the same settings to `PixelApp`.

```dart
// Chunky, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) =>
    chunkyStyle(pixelColors(brightness));

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own colours.
PixelColors pixelColors(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark().colors
    : PixelThemeData.light().colors;

/// Chunky: a pixel of 3 in place of 2, and the whole look on that grid.
PixelThemeData chunkyStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, pixelSize: 3);
```
