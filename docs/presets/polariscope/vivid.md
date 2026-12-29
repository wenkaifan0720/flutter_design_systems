# Vivid, a preset of Polariscope

Thick plastic: a press runs through five orders of colour, from first-order yellow to pale greens and pinks.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Bands: 60% → 100%
- Reach: 60% → 100%
- Orders of colour: 2.4 → 5
- Drift: 0% → 100%

## Its code

It runs as it is; in an app of your own, give the same settings to `PolariscopeApp`.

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
