# Vivid, a preset of Streamline

Brighter reflections on the chrome and a stronger lamp.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## What it changes

- Reflection: 50% → 80%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `StreamlineApp` the settings that `main` gives it.

```dart
// Vivid, a preset of Streamline.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark(effects: StreamlineEffects.vivid)
    : StreamlineThemeData.light(effects: StreamlineEffects.vivid);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
