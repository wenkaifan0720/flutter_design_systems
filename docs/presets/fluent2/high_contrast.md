# High contrast, a preset of Fluent

For people with low vision: white lines and text on black, bright blue for what is selected, yellow links and no shadows.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Based on: [Fluent’s high-contrast theme](https://github.com/microsoft/fluentui), MIT
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Fluent2App` the settings that `main` gives it.

```dart
// High contrast, a preset of Fluent based on Fluent’s high-contrast theme (MIT).
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) =>
    highContrastTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// High contrast, the same in both brightnesses.
Fluent2ThemeData highContrastTheme([Brightness? _]) =>
    Fluent2ThemeData.lapis(Brightness.dark).highContrast;
```
