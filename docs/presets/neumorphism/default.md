# Default, how Neumorphism looks without a preset

A soft design system for Flutter: every component has the colour of the page and stands out by light and shadow alone, with one accent colour.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

```dart
// Neumorphism as it ships.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    NeumorphicThemeData.porcelain(brightness);

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
