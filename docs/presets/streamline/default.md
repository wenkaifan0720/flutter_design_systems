# Default, how Streamline looks without a preset

A design system for Flutter like a machine of the 1930s: cream enamel, polished chrome, heavy buttons that go down and one warm lamp.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `StreamlineApp` the settings that `main` gives it.

```dart
// Streamline as it ships.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark()
    : StreamlineThemeData.light();

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
