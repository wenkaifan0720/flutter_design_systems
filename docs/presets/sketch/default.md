# Default, a preset of Sketch

Flutter controls drawn in pencil on calm paper: every line, circle and icon by hand, hand-lettered labels, a default blue ink, and your own colours in a few lines.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `SketchApp`.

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
