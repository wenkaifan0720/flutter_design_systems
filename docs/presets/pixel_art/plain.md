# Plain, a preset of Pixel

Flat shapes and outlines, without shading or light.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## What it changes

- Key height: 2 → Flat
- Card height: 2 → Flat
- Shading: On → Off

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PixelApp` the settings that `main` gives it.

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
