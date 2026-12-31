# Quiet, a preset of Polariscope

Fewer and softer bands of colour.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Colour: 55% → 40%
- Coloured area: 60% → 30%
- Rainbows when pressed: 2.4 → 1.2

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PolariscopeApp` the settings that `main` gives it.

```dart
// Quiet, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark(effects: PolariscopeEffects.quiet)
    : PolariscopeThemeData.light(effects: PolariscopeEffects.quiet);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
