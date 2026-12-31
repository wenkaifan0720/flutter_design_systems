# Vivid, a preset of Polariscope

The most colour: a press goes through many bands, from yellow to pale green and pink.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Colour: 60% → 100%
- Coloured area: 60% → 100%
- Rainbows when pressed: 2.4 → 5
- Movement: 0% → 100%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PolariscopeApp` the settings that `main` gives it.

```dart
// Vivid, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark(effects: PolariscopeEffects.vivid)
    : PolariscopeThemeData.light(effects: PolariscopeEffects.vivid);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
