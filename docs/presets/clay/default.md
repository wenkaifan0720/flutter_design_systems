# Default, a preset of Claymorphism

Claymorphism for Flutter: soft inflated controls, pastel colour, accessible forms, navigation and dialogs in coordinated light and dark themes.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `ClayApp`.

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
