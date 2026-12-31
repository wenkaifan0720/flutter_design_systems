# Default, how Polariscope looks without a preset

A design system for Flutter that looks like clear plastic with bands of rainbow colour in it, which bend and grow when it is pressed.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PolariscopeApp` the settings that `main` gives it.

```dart
// Polariscope as it ships.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark()
    : PolariscopeThemeData.light();

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
