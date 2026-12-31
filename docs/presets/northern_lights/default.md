# Default, how Northern Lights looks without a preset

A design system for Flutter in neutral greys with coloured light at the edges, which follows the pointer and shows what is chosen or running.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `AuroraApp` the settings that `main` gives it.

```dart
// Northern Lights as it ships.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
