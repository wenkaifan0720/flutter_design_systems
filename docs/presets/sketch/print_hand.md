# Print hand, a preset of Sketch

Neat printed letters in ballpoint on dotted paper, with round corners and dotted fills.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Corner radius: Square → 6 px
- Line thickness: 100% → 85%
- Line wobble: 100% → 80%
- Line curve: 0% → 60%
- Fill: Hatched → Dots
- Paper: Plain → Dots

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Print hand, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    printHandStyle(printHandPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Print hand: neat printed letters. The labels in Shantell Sans's hand
/// (not Caveat's script), a ballpoint whose strokes ease off at their ends
/// on dotted paper, lines that bow a little, dotted fills and gently rounded
/// corners. Standard sizes: 44 high keys and fields, a 20 checkbox.
SketchThemeData printHandStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  textTheme: SketchTextTheme.from(
    colors,
    handTypeface: SketchTextTheme.shantellSans,
  ),
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.dots(gap: 18),
  effects: const SketchEffects(
    wobble: 0.8,
    bowing: 0.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dots, spacing: 1.2),
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 3,
      small: 4,
      medium: 6,
      large: 8,
      extraLarge: 10,
    ),
  ),
  metrics: const SketchMetrics(
    fieldHeight: 44,
    switchSize: Size(48, 26),
    switchThumb: 18,
  ),
);

/// Print hand's ballpoint blue on warm paper.
SketchColors printHandPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8FA6FF) : const Color(0xFF2340A8),
  ).copyWith(
    paper: night ? const Color(0xFF1B1C22) : const Color(0xFFFBF8F1),
    hairline: night ? const Color(0xFF3A3C48) : const Color(0xFFCFC9BC),
  );
}
```
