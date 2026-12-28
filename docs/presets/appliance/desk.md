# Mixing desk, a preset of Appliance

A studio console: graphite plastic behind a perforated grille, a red signal, bar lamps, knurled knobs, a short key travel, compact controls.

- Look: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## What it changes

- Controls: standard → compact
- Plastic: grain → perforated
- Lamps: dot → bar
- Key travel: 1.5 px → 1 px

## Its code

It runs as it is; give its theme to the `ApplianceApp` of your app.

```dart
// Mixing desk, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    deskStyle(deskColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Mixing desk: a perforated grille, bar lamps, a short key travel, compact
/// controls.
ApplianceThemeData deskStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: const ApplianceTexture(
    kind: ApplianceTextureKind.perforated,
    strength: 0.6,
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.bar),
  moulding: const ApplianceMoulding(travel: 1),
);

/// Mixing desk's colours: graphite plastic and a red signal (the danger
/// lamp turns away from it).
ApplianceColors deskColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFF3B3F46),
  signal: const Color(0xFFE0352B),
);
```
