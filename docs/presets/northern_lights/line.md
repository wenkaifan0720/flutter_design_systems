# Line, a preset of Northern Lights

Only the thin bright line on the edges, without the colours that rise from it.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## What it changes

- Reach: 100% → 0%
- Height: 100% → Rim only
- Curtains: 100% → 0%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `AuroraApp` the settings that `main` gives it.

```dart
// Line, a preset of Northern Lights.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(effects: AuroraEffects.line),
    darkTheme: AuroraThemeData.dark(effects: AuroraEffects.line),
    home: const Center(child: Text('Hello')),
  ),
);
```
