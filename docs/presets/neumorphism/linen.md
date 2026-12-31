# Linen, a preset of Neumorphism

Calm and roomy: tall controls, small corners, low soft shadows, and slim checkboxes and switches.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corner radius: 12 px → 8 px
- Control size: standard → large
- Depth: 100% → 60%
- Surface: as each component has it → flat
- Softness: 100% → 120%
- Shadow strength: 100% → 70%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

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
