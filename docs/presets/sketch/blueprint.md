# Blueprint, a preset of Sketch

Like a building plan: on white in light mode and on blue in dark mode, with a grid and lines that run past the corners.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Line thickness: 100% → 140%
- Line wobble: 100% → 50%
- Fill: Hatched → Dashed
- Paper: Plain → Grid
- Lines past a corner: 100% → 160%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Blueprint, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    blueprintStyle(blueprintPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Blueprint: chalk on a drawing office's sheet. A grid in the pencil's ink,
/// a chalk line in a steadier hand running long past square corners, as a
/// draughtsman's lines cross, and dashed fills. Larger choices: a 22
/// checkbox and a 52 by 28 switch.
SketchThemeData blueprintStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.chalk,
  paper: SketchPaper.grid(
    gap: 24,
    lineColor: colors.pencil.withValues(alpha: 0.2),
  ),
  effects: const SketchEffects(
    wobble: 0.5,
    overshoot: 1.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dashed),
  ),
  metrics: const SketchMetrics(
    checkSide: 22,
    switchSize: Size(52, 28),
    tagHeight: 26,
  ),
);

/// Blueprint's colours, part of what it is: white chalk on blueprint blue in
/// dark mode, blue lines on a whiteprint in light mode, a yellow pencil for the
/// accent in dark mode.
SketchColors blueprintPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFFD45C) : const Color(0xFF1F5FBF),
    onAccent: night ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF),
  ).copyWith(
    paper: night ? const Color(0xFF12386B) : const Color(0xFFEEF3FA),
    surface: night ? const Color(0xFF164280) : const Color(0xFFF6F9FD),
    raised: night ? const Color(0xFF1A4A8E) : const Color(0xFFFFFFFF),
    sunk: night ? const Color(0xFF10305C) : const Color(0xFFE6EDF7),
    hairline: night ? const Color(0xFF3D67A3) : const Color(0xFFC3D3EA),
    pencil: night ? const Color(0xFFE8F1FF) : const Color(0xFF2A5CA8),
    text: night ? const Color(0xFFF4F8FF) : const Color(0xFF0F2C5C),
    textMuted: night ? const Color(0xFFC2D3EE) : const Color(0xFF3B5A8C),
    disabledLine: night ? const Color(0xFF87A2CC) : const Color(0xFF7B93BB),
    disabledFill: night ? const Color(0xFF1C4278) : const Color(0xFFE1E8F2),
  );
}
```
