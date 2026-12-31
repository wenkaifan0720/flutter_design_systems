# Square, a preset of Nothing OS

Small corners everywhere, also on buttons.

- Design system: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md)
- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`

## What it changes

- Button corners: round → 4 px
- Card corners: 24 px → 4 px
- Field corners: 11 px → 4 px
- Dialog corners: 28 px → 4 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NothingApp` the settings that `main` gives it.

```dart
// Square, a preset of Nothing OS.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(corners: const NothingCorners.all(4)),
    darkTheme: NothingThemeData.dark(corners: const NothingCorners.all(4)),
    home: const Center(child: Text('Hello')),
  ),
);
```
