# Default, how Pixel looks without a preset

A pixel art design system for Flutter: every line, corner, letter and icon on one coarse grid, with hard edges and no blur on any screen.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PixelApp` the settings that `main` gives it.

```dart
// Pixel as it ships.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark()
    : PixelThemeData.light();

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
