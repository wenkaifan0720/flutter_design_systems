# Full projection, a preset of Hologram

A deep raster, a cone of light under every surface, split edges and deeper parallax.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## What it changes

- Raster: 100% → 200%
- Glow: 100% → 180%
- Depth: 100% → 150%
- Flicker: 100% → 200%
- Rise: 100% → 150%

## Its code

It runs as it is; in an app of your own, give the same settings to `HologramApp`.

```dart
// Full projection, a preset of Hologram.
// Add the package first: flutter pub add hologram_ui
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? HologramThemeData.dark(effects: HologramEffects.fullProjection)
    : HologramThemeData.light(effects: HologramEffects.fullProjection);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
