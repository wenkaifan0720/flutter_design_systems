# Default, how Mac OS 9 looks without a preset

A design system for Flutter in the style of Mac OS 8 and 9: warm grey windows, rounded buttons and letters made of pixels.

- Design system: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md)
- Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MacOs9App` the settings that `main` gives it.

```dart
// Mac OS 9 as it ships.
// Add the package first: flutter pub add mac_os_9_ui
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  MacOs9App(
    theme: MacOs9ThemeData.light(),
    darkTheme: MacOs9ThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
