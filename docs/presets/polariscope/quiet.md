# Quiet, a preset of Polariscope

Thin plastic: first- and second-order colour only, and softer moulding stress.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Bands: 60% → 40%
- Reach: 60% → 30%
- Orders of colour: 2.4 → 1.2

## Its code

It runs as it is; in an app of your own, give the same settings to `PolariscopeApp`.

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
