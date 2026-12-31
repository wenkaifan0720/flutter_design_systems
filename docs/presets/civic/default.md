# Default, how Civic looks without a preset

A design system for Flutter in the style of public services: one thing on a page, large text, a yellow focus and errors in full words.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CivicApp` the settings that `main` gives it.

```dart
// Civic as it ships.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) =>
    CivicThemeData.fromPalette(CivicThemeData.defaultPalette, brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
