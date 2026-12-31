# Pillow, a preset of Neumorphism

Soft and round: buttons, chips and fields with round ends, wide soft shadows, tall controls and slow animations.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corner radius: 12 px → 18 px
- Control size: standard → roomy
- Depth: 100% → 110%
- Surface: as each component has it → convex
- Softness: 100% → 140%
- Shadow strength: 100% → 90%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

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

/// [theme] with the shapes its buttons and fields name, Pillow's capsules and Pebble's stones, as round as its scale: a
/// capsule's end is the most a round end reaches, a stone's corner a control's. A shape rather than corners, as the
/// words of a button keep clear of its shape alone.
NeumorphicThemeData shapedKeys(NeumorphicThemeData theme) {
  final shapes = theme.shapes;
  NeumorphicStyle? cut(NeumorphicStyle? style) {
    final OutlinedBorder shape;
    switch (style?.shape?.resolve(const {})) {
      case NeumorphicStadiumBorder():
        shape = NeumorphicStadiumBorder(
          maxRadius: shapes.corners.fullMaxRadius ?? 24,
        );
      case NeumorphicRoundedBorder():
        shape = shapes.corner(shapes.control);
      default:
        return style;
    }
    return style!.copyWith(shape: WidgetStatePropertyAll(shape));
  }

  return theme.copyWith(
    buttonStyle: cut(theme.buttonStyle),
    filledButtonStyle: cut(theme.filledButtonStyle),
    textButtonStyle: cut(theme.textButtonStyle),
    textFieldStyle: cut(theme.textFieldStyle),
  );
}

/// Pillow: capsule keys, chips and fields; swelling (convex) faces; 18 px controls and 28 px slabs; a wider blur; one
/// density step out (controls 52 high); a slower press.
NeumorphicThemeData pillowStyle(NeumorphicColors colors) {
  const capsule = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicStadiumBorder()),
  );
  return shapedKeys(
    NeumorphicThemeData(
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
    ),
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
