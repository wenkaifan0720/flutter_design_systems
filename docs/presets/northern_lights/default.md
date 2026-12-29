# Default, a preset of Northern Lights

Flutter controls in neutral greys with coloured light at their edges: it follows the pointer and shows what is chosen, running or in use.

- Design system: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md)
- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `AuroraApp`.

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
