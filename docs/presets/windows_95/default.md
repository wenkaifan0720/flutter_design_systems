# Default, how Windows 95 looks without a preset

A design system for Flutter in the style of Windows 95 and 98: grey windows, edges one pixel wide and letters made of pixels.

- Design system: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md)
- Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Win95App` the settings that `main` gives it.

```dart
// Windows 95 as it ships.
// Add the package first: flutter pub add windows_95_ui
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  Win95App(
    theme: Win95ThemeData.light(),
    home: const Center(child: Text('Hello')),
  ),
);
```
