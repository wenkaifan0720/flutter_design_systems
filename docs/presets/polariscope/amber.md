# Amber, a preset of Polariscope

Amber for the main button, what is selected and the focus, with calm bands.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## What it changes

- Colour: 55% → 40%
- Dye: Clear → Amber
- Coloured area: 60% → 30%
- Main colour: #16191c → #ffa826

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PolariscopeApp` the settings that `main` gives it.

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
