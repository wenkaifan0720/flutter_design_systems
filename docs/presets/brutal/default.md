# Default, how Brutalism looks without a preset

A neo-brutalist design system for Flutter: heavy black lines, square corners, large bold text and a hard shadow under what can be pressed.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `BrutalApp` the settings that `main` gives it.

```dart
// Brutalism as it ships.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    BrutalThemeData.fromPalette(BrutalThemeData.defaultPalette, brightness);

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
