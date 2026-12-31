# Lab bench, a preset of Appliance

Like a laboratory instrument: smooth white plastic with cobalt blue as the accent, small corners, lamps like rings and compact controls.

- Design system: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## What it changes

- Corner radius: 10 px → 7.5 px
- Control size: Standard → Compact
- Surface: Grain → Smooth
- Lamps: Dot → Ring

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ApplianceApp` the settings that `main` gives it.

```dart
// Lab bench, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    labStyle(labColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Lab bench: smooth plastic, tighter corners, ring lamps, compact controls.
ApplianceThemeData labStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(0.75),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring),
);

/// Lab bench's colours: cool-white plastic and a cobalt signal.
ApplianceColors labColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE3EAF2),
  signal: const Color(0xFF2160D6),
);
```
