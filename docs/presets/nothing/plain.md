# Plain, a preset of Nothing OS

One plain typeface for the titles and the figures too.

- Design system: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md)
- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`

## What it changes

- Titles: slab serif → plain
- Figures: in dots → plain

## Its code

It runs as it is; in an app of your own, give the same settings to `NothingApp`.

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
