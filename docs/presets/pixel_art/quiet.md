# Quiet, a preset of Pixel

Keys keep their bands and bevels; windows are flat, with no light and no drop.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## What it changes

- Relief: bands and bevels → on keys only

## Its code

It runs as it is; in an app of your own, give the same settings to `PixelApp`.

```dart
// Quiet, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark(effects: PixelEffects.quiet)
    : PixelThemeData.light(effects: PixelEffects.quiet);

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
