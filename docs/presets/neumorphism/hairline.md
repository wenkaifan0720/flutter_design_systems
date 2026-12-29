# Hairline, a preset of Neumorphism

The relief let down until almost nothing is left of it, and a fine line round every part in its place.

- Design system: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md)
- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`

## What it changes

- Shadow strength: 100% → 10%

## Its code

It runs as it is; in an app of your own, give the same settings to `NeumorphicApp`.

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
