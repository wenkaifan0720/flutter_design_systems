# Quiet, a preset of Streamline

Satin chrome with soft reflections.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## What it changes

- Chrome: mirror → satin
- Reflection: 50% → 30%
- Lamp: 100% → 60%

## Its code

It runs as it is; in an app of your own, give the same settings to `StreamlineApp`.

```dart
// Quiet, a preset of Streamline.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark(effects: StreamlineEffects.quiet)
    : StreamlineThemeData.light(effects: StreamlineEffects.quiet);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
