# Plain, a preset of Pixel

Flat faces and outlines on the pixel grid: no bands, bevels or light.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## What it changes

- Relief: bands and bevels → none

## Its code

It runs as it is; in an app of your own, give the same settings to `PixelApp`.

```dart
// Plain, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark(effects: PixelEffects.plain)
    : PixelThemeData.light(effects: PixelEffects.plain);

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
