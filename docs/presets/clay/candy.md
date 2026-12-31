# Glossy candy, a preset of Claymorphism

Like sweets: glossy shapes with a bright reflection, shadows in the button’s own colour and buttons with round ends.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## What it changes

- Puffiness: 100% → 120%
- Surface: satin → glossy

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ClayApp` the settings that `main` gives it.

```dart
// Glossy candy, a preset of Claymorphism.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    candyStyle(candyColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Glossy candy: pieces glazed with a bright streak, shadows in the key's
/// own hue (deepened), pill keys and a deeper relief.
ClayThemeData candyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(depth: 1.2),
  sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 1),
  shadowTint: ClayShadowTint.color(
    RawHct.fromColor(colors.accent)
        .withTone(colors.brightness == Brightness.dark ? 19 : 42)
        .toColor(),
  ),
  filledButtonStyle: const ClayStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  ),
  buttonStyle: const ClayStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  ),
);

/// Glossy candy's colours: a strawberry key, sugar-pink pieces on a pale
/// pink ground.
ClayColors candyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: const Color(0xFFFF4F8B),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF26101B) : const Color(0xFFFCEEF3),
    backgroundShade: night ? const Color(0xFF0A0206) : const Color(0xFFA23A63),
    clay: night ? const Color(0xFF45192E) : const Color(0xFFF8D3E1),
    clayShade: night ? const Color(0xFF13040B) : const Color(0xFFB0436E),
    well: night ? const Color(0xFF1D0913) : const Color(0xFFF5DCE6),
  );
}
```
