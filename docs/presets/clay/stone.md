# Matte stone, a preset of Claymorphism

Calm and matt: flatter shapes with grey shadows, smaller corners and compact controls.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## What it changes

- Corner radius: 9 px → 7 px
- Puffiness: 100% → 60%
- Shadow: 100% → 70%
- Surface: Satin → Matte
- Control size: Standard → Compact

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ClayApp` the settings that `main` gives it.

```dart
// Matte stone, a preset of Claymorphism.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    stoneStyle(stoneColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Matte stone: chalky matte pieces, a low relief with grey shadows,
/// tighter corners and compact controls.
ClayThemeData stoneStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  density: ClayDensity.compact,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 0.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(0.8),
  ),
  sheen: ClaySheen.matte,
  shadowTint: ClayShadowTint.neutral,
  relief: const ClayRelief(light: 0.7, shade: 0.8, shadow: 0.7),
);

/// Matte stone's colours: a slate key on a warm grey stone ground, pieces a
/// shade lighter.
ClayColors stoneColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF8FA6BF) : const Color(0xFF4A6178),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF1E1C1A) : const Color(0xFFE4E0D9),
    backgroundShade: night ? const Color(0xFF080706) : const Color(0xFF6E655A),
    clay: night ? const Color(0xFF2F2C29) : const Color(0xFFF1EEE9),
    clayShade: night ? const Color(0xFF0C0B0A) : const Color(0xFF746A5E),
    well: night ? const Color(0xFF161513) : const Color(0xFFD9D4CC),
    text: night ? const Color(0xFFF1EDE7) : const Color(0xFF2B2722),
    textSecondary: night ? const Color(0xFFBDB5AA) : const Color(0xFF5F5850),
  );
}
```
