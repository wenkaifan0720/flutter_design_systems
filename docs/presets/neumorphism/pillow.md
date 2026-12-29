# Pillow, a preset of Neumorphism

Soft and round: capsule keys, chips and fields, swelling faces, a wider blur, roomy controls and an unhurried press.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corners: 12 px → 18 px
- Controls: standard → roomy
- Relief: 100% → 110%
- Faces: as each part has it → convex
- Shadow blur: 100% → 140%
- Shadow strength: 100% → 90%

## Its code

It runs as it is; in an app of your own, give the same settings to `NeumorphicApp`.

```dart
// Pillow, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    pillowStyle(pillowColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// A part shape for every part [style] names: capsules for Pillow's keys.
NeumorphicStyle _shaped(OutlinedBorder shape) =>
    NeumorphicStyle(shape: WidgetStatePropertyAll(shape));

/// Pillow: capsule keys, chips and fields; swelling (convex) faces; 18 px controls and 28 px slabs; a wider blur; one
/// density step out (controls 52 high); a slower press.
NeumorphicThemeData pillowStyle(NeumorphicColors colors) {
  final capsule = _shaped(const NeumorphicStadiumBorder(maxRadius: 40));
  return NeumorphicThemeData(
    colors: colors,
    density: const NeumorphicDensity(horizontal: 1, vertical: 1),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 12,
        medium: 18,
        large: 28,
        extraLarge: 32,
        fullMaxRadius: 40,
      ),
      depth: 1.1,
    ),
    relief: NeumorphicReliefStyle.standard.copyWith(
      form: NeumorphicForm.convex,
      blur: 1.35,
      intensity: .95,
    ),
    motion: const NeumorphicMotion(
      press: Duration(milliseconds: 220),
      state: Duration(milliseconds: 200),
      move: Duration(milliseconds: 240),
      raise: Duration(milliseconds: 300),
      travel: Duration(milliseconds: 340),
      leave: Duration(milliseconds: 160),
    ),
    buttonStyle: capsule,
    filledButtonStyle: capsule,
    textButtonStyle: capsule,
    textFieldStyle: capsule,
  );
}

/// Pillow's colours: a blush stone wall and coral.
NeumorphicColors pillowColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFE9E1DA),
      pigment: const Color(0xFFD0604A),
      brightness: brightness,
    ).colors;
```
