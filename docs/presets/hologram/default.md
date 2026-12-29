# Default, a preset of Hologram

Flutter controls drawn as projected light: one hue rising from emitter lines, lit edges over faint planes, a fine scan raster and crisp solid words, in dark or light mode.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `HologramApp`.

```dart
// Hologram as it ships.
// Add the package first: flutter pub add hologram_ui
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? HologramThemeData.dark()
    : HologramThemeData.light();

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
