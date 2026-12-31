# Default, how Hologram looks without a preset

A design system for Flutter drawn as light in a dark room: glowing panes with bright edges, fine scan lines and sharp text, all in one colour.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HologramApp` the settings that `main` gives it.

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
