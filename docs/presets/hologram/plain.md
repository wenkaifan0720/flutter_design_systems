# Plain, a preset of Hologram

Only bright edges on faint panels, without scan lines or flicker.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## What it changes

- Light lines: Normal → Off
- Glow: 100% → 40%
- Depth: 100% → 0%
- Flicker: 100% → 0%
- Light at the lower edge: 100% → 60%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HologramApp` the settings that `main` gives it.

```dart
// Plain, a preset of Hologram.
// Add the package first: flutter pub add hologram_ui
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? HologramThemeData.dark(effects: HologramEffects.plain)
    : HologramThemeData.light(effects: HologramEffects.plain);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
