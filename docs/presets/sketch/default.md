# Default, how Sketch looks without a preset

A hand-drawn design system for Flutter: every line, circle and icon in pencil on calm paper, with hand lettering for titles and buttons.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Sketch as it ships.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    SketchThemeData.of(brightness);

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
