# Compact, a preset of One UI

Smaller corners, no empty space above the titles, and a bar that is fixed to the bottom edge.

- Design system: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md)
- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`

## What it changes

- Corner radius: 100% → 60%
- Space above a title: 100% → 0%
- Navigation bar: floating → fixed

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `OneApp` the settings that `main` gives it.

```dart
// Compact, a preset of One UI.
// Add the package first: flutter pub add one_design_ui
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      feel: const OneFeel(corners: 0.6, headroom: 0),
      bar: OneBarPlace.fixed,
    ),
    darkTheme: OneThemeData.dark(
      feel: const OneFeel(corners: 0.6, headroom: 0),
      bar: OneBarPlace.fixed,
    ),
    home: const Center(child: Text('Hello')),
  ),
);
```
