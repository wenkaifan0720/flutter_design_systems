# Default, how Gloss looks without a preset

A skeuomorphic design system for Flutter: glossy buttons, recessed panels, and bars that look like glass tubes filled with colour.

- Design system: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlossApp` the settings that `main` gives it.

```dart
// Gloss as it ships.
// Add the package first: flutter pub add gloss_ui
import 'package:gloss_ui/gloss_ui.dart';

GlossThemeData themeFor(Brightness brightness) =>
    GlossThemeData.jade(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
