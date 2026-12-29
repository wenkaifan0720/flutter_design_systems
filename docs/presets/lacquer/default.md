# Default, a preset of Art Deco

Art Deco for Flutter: controls in black lacquer inlaid with brass, stepped cards, inlaid focus lines and lacquers of your own, in light and dark mode.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `LacquerApp`.

```dart
// Art Deco as it ships.
// Add the package first: flutter pub add lacquer_ui
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) =>
    LacquerThemeData.fromPalette(LacquerThemeData.defaultPalette, brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
