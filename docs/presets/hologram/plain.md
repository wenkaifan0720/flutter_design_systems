# Plain, a preset of Hologram

The identity alone: light edges on faint planes over their emitters, no raster, no jitter.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## What it changes

- Raster: 100% → 0%
- Glow: 100% → 40%
- Depth: 100% → 0%
- Flicker: 100% → 0%
- Rise: 100% → 60%

## Its code

It runs as it is; in an app of your own, give the same settings to `HologramApp`.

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
