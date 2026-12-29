# Plain, a preset of Northern Lights

A night without lights.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## What it changes

- Light: 100% → 0%

## Its code

It runs as it is; in an app of your own, give the same settings to `AuroraApp`.

```dart
// Plain, a preset of Northern Lights.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(effects: AuroraEffects.plain),
    darkTheme: AuroraThemeData.dark(effects: AuroraEffects.plain),
    home: const Center(child: Text('Hello')),
  ),
);
```
