# Default, a preset of Pixel

Flutter controls drawn as pixel art: one chunky grid snapped to the device's pixels, stepped corners, hard bevels, dithered light, pixel fonts and icons, in its palette or yours.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `PixelApp`.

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
