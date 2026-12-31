# Plain, a preset of Northern Lights

No coloured light at all.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## What it changes

- Light: 100% → None

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `AuroraApp` the settings that `main` gives it.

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
