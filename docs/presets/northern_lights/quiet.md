# Quiet, a preset of Northern Lights

A hazy night: half the light, no curtains and little drift.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## What it changes

- Light: 100% → 50%
- Reach: 100% → 70%
- Height: 100% → 70%
- Curtains: 100% → 0%
- Drift: 100% → 50%

## Its code

It runs as it is; in an app of your own, give the same settings to `AuroraApp`.

```dart
// Quiet, a preset of Northern Lights.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(effects: AuroraEffects.quiet),
    darkTheme: AuroraThemeData.dark(effects: AuroraEffects.quiet),
    home: const Center(child: Text('Hello')),
  ),
);
```
