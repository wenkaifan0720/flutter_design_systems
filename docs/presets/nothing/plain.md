# Plain, a preset of Nothing OS

Titles and numbers in one plain typeface, without dots.

- Design system: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md)
- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`

## What it changes

- Titles: slab serif → plain
- Numbers: in dots → plain

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NothingApp` the settings that `main` gives it.

```dart
// Plain, a preset of Nothing OS.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    darkTheme: NothingThemeData.dark(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    home: const Center(child: Text('Hello')),
  ),
);
```
