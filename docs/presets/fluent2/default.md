# Default, a preset of Fluent

Fluent for Flutter, after Microsoft's Fluent 2: forms, navigation, data grids and charts in Fluent's colours or your brand's, in light and dark mode, on acrylic with Fluent icons.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `Fluent2App`.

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
