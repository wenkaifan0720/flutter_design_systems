# Amber, a preset of Polariscope

Amber resin in the main action, the chosen item and the focus, and calm bands at rest.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Bands: 60% → 40%
- Reach: 60% → 30%
- Main colour: #16191c → #ffa826

## Its code

It runs as it is; in an app of your own, give the same settings to `PolariscopeApp`.

```dart
// Amber, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    amberStyle(polariscopeColors(brightness));

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own colours.
PolariscopeColors polariscopeColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark().colors
    : PolariscopeThemeData.light().colors;

/// Amber: the parts that carry meaning moulded in amber resin, and fewer
/// bands at rest. The dye brings the main action's amber into any colours.
PolariscopeThemeData amberStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors).copyWith(
      dye: PolariscopeDye.amber,
      effects: PolariscopeEffects.standard.copyWith(
        bands: PolariscopeBands.calm,
      ),
    );
```
