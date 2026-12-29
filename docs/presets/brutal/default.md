# Default, a preset of Brutalism

Brutalism for Flutter, a neo-brutalist design system: heavy black rules, square corners, a hard shadow under what you can press and one flat colour block a screen.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `BrutalApp`.

```dart
// Brutalism as it ships.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    BrutalThemeData.fromPalette(BrutalThemeData.defaultPalette, brightness);

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
