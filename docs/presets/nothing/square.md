# Square, a preset of Nothing OS

Corners of 4 px on every part, the buttons too.

- Design system: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md)
- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`

## What it changes

- Buttons: round → 4 px
- Cards: 24 px → 4 px
- Fields: 11 px → 4 px
- Dialogs: 28 px → 4 px

## Its code

It runs as it is; in an app of your own, give the same settings to `NothingApp`.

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
