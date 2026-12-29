# Linen, a preset of Neumorphism

Quiet print, calm and roomy: tall controls, small corners, a low relief in soft light, slim checks and switch.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corners: 12 px → 8 px
- Controls: standard → large
- Relief: 100% → 60%
- Faces: as each part has it → flat
- Shadow blur: 100% → 120%
- Shadow strength: 100% → 70%

## Its code

It runs as it is; in an app of your own, give the same settings to `NeumorphicApp`.

```dart
// Linen, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    linenStyle(linenColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Linen: quiet print, calm and roomy. Two density steps taller (controls 56 high, at the look's own widths), small
/// squared corners (8 px controls), a low relief (depth 0.6, intensity 0.7) in a softer light (blur 1.2) on one-tone faces,
/// fields sunk half as deep again as its keys stand, slim 24 px checks and a slim switch, unhurried motion, and a
/// focus that lifts half as far again so it still shows on the shallow faces.
NeumorphicThemeData linenStyle(NeumorphicColors colors) => NeumorphicThemeData(
  colors: colors,
  density: const NeumorphicDensity(vertical: 2),
  shapeScheme: const RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 6,
      medium: 8,
      large: 12,
      extraLarge: 16,
      fullMaxRadius: 24,
    ),
    depth: .6,
  ),
  relief: NeumorphicReliefStyle.standard.copyWith(
    form: NeumorphicForm.flat,
    intensity: .7,
    blur: 1.2,
    focusLift: 1.5,
  ),
  motion: const NeumorphicMotion(
    press: Duration(milliseconds: 200),
    state: Duration(milliseconds: 220),
    move: Duration(milliseconds: 260),
    raise: Duration(milliseconds: 280),
    travel: Duration(milliseconds: 320),
  ),
  textFieldStyle: const NeumorphicStyle(depth: WidgetStatePropertyAll(.5)),
  checkboxStyle: const NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 5)),
    fixedSize: WidgetStatePropertyAll(Size.square(24)),
  ),
  switchStyle: const NeumorphicStyle(
    fixedSize: WidgetStatePropertyAll(Size(52, 26)),
  ),
);

/// Linen's colours: a warm linen wall and ink blue, its marks a lighter blue in dark mode.
NeumorphicColors linenColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFEEEAE2),
      pigment: const Color(0xFF2F4A7A),
      brightness: brightness,
    ).colors.copyWith(
      pigmentMark: brightness == Brightness.dark
          ? const Color(0xFF86A2DA)
          : null,
    );
```
