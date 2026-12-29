# Default, a preset of Gloss

Skeuomorphic widgets for Flutter with glazed controls, recessed panels, accessible forms, navigation, and charts in coordinated light and dark themes.

- Design system: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `GlossApp`.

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
