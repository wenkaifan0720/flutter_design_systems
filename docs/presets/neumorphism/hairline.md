# Hairline, a preset of Neumorphism

Almost no shadows, and a thin line around everything in their place.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Shadow strength: 100% → 10%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `NeumorphicApp` the settings that `main` gives it.

```dart
// Hairline, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    hairlineStyle(neumorphismColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own colours, Porcelain's.
NeumorphicColors neumorphismColors(Brightness brightness) =>
    NeumorphicThemeData.porcelain(brightness).colors;

/// Hairline: a tenth of the relief. Below a fifth the look draws a fine line round every part in place of the shadows.
/// Its colours are the look's own.
NeumorphicThemeData hairlineStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(
      colors: colors,
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: .1),
    );
```
