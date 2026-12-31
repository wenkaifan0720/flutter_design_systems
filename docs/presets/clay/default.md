# Default, how Claymorphism looks without a preset

A claymorphic design system for Flutter: soft, round controls that look like clay on a pale background, with one accent colour.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ClayApp` the settings that `main` gives it.

```dart
// Claymorphism as it ships.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    ClayThemeData.fromPalette(ClayThemeData.defaultPalette, brightness);

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
