# Dots and slab, how Nothing OS looks without a preset

A design system for Flutter based on Nothing OS 5: black, white and grey, round buttons and numbers made of dots. Not affiliated with or endorsed by Nothing Technology.

- Design system: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md)
- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NothingApp` the settings that `main` gives it.

```dart
// Nothing OS as it ships.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
