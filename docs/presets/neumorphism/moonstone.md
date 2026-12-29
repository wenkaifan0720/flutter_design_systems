# Moonstone, a preset of Neumorphism

Dark-first: keys, fields and round icon keys dished into the stone, under a cool blue accent.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corners: 12 px → 16 px
- Faces: as each part has it → concave
- Shadow strength: 100% → 110%

## Its code

It runs as it is; in an app of your own, give the same settings to `NeumorphicApp`.

```dart
// Moonstone, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    moonstoneStyle(moonstoneColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Moonstone: dished. Keys, icon keys and fields are concave in their own tones, so each reads pressed into the stone
/// at a glance, while the act stays a raised face of the cool blue; round icon keys and radios, 30 px squircle checks,
/// 16 px controls and 24 px slabs, a slightly stronger light (intensity 1.15).
NeumorphicThemeData moonstoneStyle(NeumorphicColors colors) {
  final dished = <RawStyleSlot<Object?>, WidgetStateProperty<Object?>>{
    NeumorphicReliefStyle.slot: const WidgetStatePropertyAll(
      NeumorphicReliefStyle(form: NeumorphicForm.concave),
    ),
  };
  final ground = WidgetStatePropertyAll(colors.background);
  return NeumorphicThemeData(
    colors: colors,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 10,
        medium: 16,
        large: 24,
        extraLarge: 24,
        fullMaxRadius: 24,
      ),
      depth: 1,
    ),
    relief: NeumorphicReliefStyle.standard.copyWith(
      form: NeumorphicForm.concave,
      intensity: 1.15,
    ),
    buttonStyle: NeumorphicStyle(backgroundColor: ground, slots: dished),
    // buttonStyle is every button's, the act's too: the act keeps the accent, undished, its words in the accent's ink.
    filledButtonStyle: NeumorphicStyle(
      backgroundColor: WidgetStatePropertyAll(colors.accent),
      slots: const {
        NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
          NeumorphicReliefStyle(form: NeumorphicForm.flat),
        ),
      },
    ),
    iconButtonStyle: NeumorphicStyle(
      shape: const WidgetStatePropertyAll(NeumorphicCircleBorder()),
      backgroundColor: ground,
      slots: dished,
    ),
    textFieldStyle: NeumorphicStyle(backgroundColor: ground, slots: dished),
    checkboxStyle: const NeumorphicStyle(
      shape: WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 10)),
      fixedSize: WidgetStatePropertyAll(Size.square(30)),
    ),
    radioStyle: const NeumorphicStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(30)),
    ),
  );
}

/// Moonstone's colours: a blue slate wall (pale in light mode) and a cool blue.
NeumorphicColors moonstoneColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFF2A3140),
      pigment: const Color(0xFF5E9BF0),
      brightness: brightness,
    ).colors;
```
