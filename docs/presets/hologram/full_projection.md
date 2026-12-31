# Full projection, a preset of Hologram

All effects turned up: strong scan lines, light under every panel, split edges and more depth.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## What it changes

- Line strength: 100% → 200%
- Glow: 100% → 175%
- Depth: 100% → 150%
- Flicker: 100% → 200%
- Light at the lower edge: 100% → 150%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HologramApp` the settings that `main` gives it.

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
