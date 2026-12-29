# High contrast, a preset of Fluent

For people with low vision: white lines and words on black, bright blue for what is chosen, yellow links and no shadow.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- After: [Fluent’s high-contrast theme](https://github.com/microsoft/fluentui), MIT
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `Fluent2App`.

```dart
// High contrast, a preset of Fluent after Fluent’s high-contrast theme (MIT).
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
