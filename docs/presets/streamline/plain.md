# Plain, a preset of Streamline

Brushed chrome with no reflection and no ornament.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## What it changes

- Chrome: mirror → brushed
- Reflection: 50% → 0%
- Lamp: 100% → 30%
- Ornament: on → off

## Its code

It runs as it is; in an app of your own, give the same settings to `StreamlineApp`.

```dart
// Plain, a preset of Streamline.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark(effects: StreamlineEffects.plain)
    : StreamlineThemeData.light(effects: StreamlineEffects.plain);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
