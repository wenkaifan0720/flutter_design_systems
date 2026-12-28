# Quiet, a preset of Backlit

The lamps turned down: less light, and closer to the edge.

- Look: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md)
- Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`

## What it changes

- Light: 100% → 40%
- Reach: 100% → 60%
- Gap to the wall: 100% → 80%
- Light along a line: 100% → 70%

## Its code

It runs as it is; give its theme to the `BacklitApp` of your app.

```dart
// Quiet, a preset of Backlit.
// Add the package first: flutter pub add backlit_ui
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(effects: BacklitEffects.quiet),
    darkTheme: BacklitThemeData.dark(effects: BacklitEffects.quiet),
    home: const Center(child: Text('Hello')),
  ),
);
```
