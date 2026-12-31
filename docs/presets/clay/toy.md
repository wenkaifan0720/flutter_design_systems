# Puffy toy, a preset of Claymorphism

The roundest and thickest clay, with strong light, a soft shadow and buttons that are squashed when pressed.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## What it changes

- Corner radius: 9 px → 13.5 px
- Puffiness: 100% → 160%
- Shadow: 100% → 120%
- Pressed: Sinks → Squashes

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ClayApp` the settings that `main` gives it.

```dart
// Puffy toy, a preset of Claymorphism.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    toyStyle(toyColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Puffy toy: the roundest and deepest clay with a strong light and a soft
/// shadow, and keys that squash under a finger.
ClayThemeData toyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 1.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(1.5),
  ),
  relief: const ClayRelief(light: 1.25, shadow: 1.2, softness: 1.3),
  press: ClayPress.squash,
);

/// Puffy toy's colours: a royal blue key on a sky ground.
ClayColors toyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF5C9BFF) : const Color(0xFF2A73F5),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF0F1A2E) : const Color(0xFFE2EEFF),
    backgroundShade: night ? const Color(0xFF03070F) : const Color(0xFF3A5A9A),
    clay: night ? const Color(0xFF1F2E4C) : const Color(0xFFFCFDFF),
    clayShade: night ? const Color(0xFF050B18) : const Color(0xFF4A6CB0),
    well: night ? const Color(0xFF0A1424) : const Color(0xFFD3E3FA),
  );
}
```
