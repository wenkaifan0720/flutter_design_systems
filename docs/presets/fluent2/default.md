# Default, how Fluent looks without a preset

A design system for Flutter based on Microsoft's Fluent 2: white cards on soft grey, small quiet controls and one blue. Not affiliated with or endorsed by Microsoft.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Fluent2App` the settings that `main` gives it.

```dart
// Fluent as it ships.
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) =>
    Fluent2ThemeData.lapis(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
