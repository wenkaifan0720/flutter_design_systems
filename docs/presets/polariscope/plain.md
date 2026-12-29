# Plain, a preset of Polariscope

Stress as greys of the first order: no interference colours; outlines and touches still show.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Bands: 60% → 0%
- Orders of colour: 2.4 → 0.4

## Its code

It runs as it is; in an app of your own, give the same settings to `PolariscopeApp`.

```dart
// Plain, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark(effects: PolariscopeEffects.plain)
    : PolariscopeThemeData.light(effects: PolariscopeEffects.plain);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
