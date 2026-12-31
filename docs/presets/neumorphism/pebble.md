# Pebble, a preset of Neumorphism

Like smooth stones: round checkboxes, tall rounded buttons and deep shadows.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Corner radius: 12 px → 22 px
- Depth: 100% → 140%
- Shadow strength: 100% → 110%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

```dart
// Pebble, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    pebbleStyle(pebbleColors(brightness));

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

/// Pebble: smooth stones. Round domed checks and radios at 32, domed keys 52 high with 22 px corners and round icon
/// keys, convex chips, 56 high fields, a bigger switch, and a deep relief (depth 1.35, intensity 1.1).
NeumorphicThemeData pebbleStyle(NeumorphicColors colors) {
  const domed = {
    NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
      NeumorphicReliefStyle(form: NeumorphicForm.dome),
    ),
  };
  const stone = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicRoundedBorder()),
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
    slots: domed,
  );
  return shapedKeys(
    NeumorphicThemeData(
      colors: colors,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 10,
          small: 14,
          medium: 22,
          large: 30,
          extraLarge: 34,
          fullMaxRadius: 28,
        ),
        depth: 1.35,
      ),
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: 1.1),
      buttonStyle: stone,
      filledButtonStyle: stone,
      iconButtonStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(52)),
        slots: domed,
      ),
      checkboxStyle: const NeumorphicStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
        fixedSize: WidgetStatePropertyAll(Size.square(32)),
        slots: domed,
      ),
      radioStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(32)),
        slots: domed,
      ),
      switchStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size(64, 36)),
      ),
      chipStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
        slots: {
          NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
            NeumorphicReliefStyle(form: NeumorphicForm.convex),
          ),
        },
      ),
      segmentedButtonStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
      ),
      // At least this tall: it grows with its lines and with the reader's letters.
      textFieldStyle: const NeumorphicStyle(
        shape: WidgetStatePropertyAll(NeumorphicRoundedBorder()),
        minimumSize: WidgetStatePropertyAll(Size(0, 56)),
      ),
    ),
  );
}

/// Pebble's colours: a sage stone wall and jade, its marks a lighter jade in dark mode.
NeumorphicColors pebbleColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFD8DDD5),
      pigment: const Color(0xFF3B7A63),
      brightness: brightness,
    ).colors.copyWith(
      pigmentMark: brightness == Brightness.dark
          ? const Color(0xFF6BB598)
          : null,
    );
```
