# Console, a preset of Neumorphism

For work: compact controls, small corners, short sharp shadows and fast animations.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corner radius: 12 px → 8 px
- Control size: standard → compact
- Depth: 100% → 80%
- Surface: as each component has it → flat
- Softness: 100% → 70%
- Shadow strength: 100% → 110%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

```dart
// Console, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    consoleStyle(consoleColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Console: compact controls, 4 to 14 px corners, a shallow crisp relief (depth 0.8, blur 0.7, intensity 1.1), a
/// focus that lifts a little further, quick motion.
NeumorphicThemeData consoleStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(
      colors: colors,
      density: NeumorphicDensity.compact,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 4,
          small: 6,
          medium: 8,
          large: 12,
          extraLarge: 14,
          fullMaxRadius: 12,
        ),
        depth: .8,
      ),
      relief: NeumorphicReliefStyle.standard.copyWith(
        form: NeumorphicForm.flat,
        blur: .7,
        intensity: 1.1,
        focusLift: 1.2,
      ),
      motion: const NeumorphicMotion(
        press: Duration(milliseconds: 100),
        state: Duration(milliseconds: 100),
        move: Duration(milliseconds: 120),
        raise: Duration(milliseconds: 150),
        travel: Duration(milliseconds: 200),
        leave: Duration(milliseconds: 90),
      ),
    );

/// Console's colours: a cool grey panel and a signal orange.
NeumorphicColors consoleColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFD3D8DE),
      pigment: const Color(0xFFD9601C),
      brightness: brightness,
    ).colors;
```
