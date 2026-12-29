# Compact, a preset of One UI

Smaller corners, titles without the room over them, and a bar that stays in its place.

- Design system: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md)
- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`

## What it changes

- Corners: 100% → 60%
- Room over a title: 100% → 0%
- Bar: floating → fixed

## Its code

It runs as it is; in an app of your own, give the same settings to `OneApp`.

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
