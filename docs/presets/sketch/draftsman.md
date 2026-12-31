# Draftsman, a preset of Sketch

Like a technical drawing: thin steady lines on squared paper, square corners, crossed lines for shade and compact controls.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Line thickness: 100% → 80%
- Line wobble: 100% → 30%
- Fill: hatched → cross-hatched
- Paper: plain → grid
- Button height: 44 px → 36 px
- Lines past a corner: 100% → 0%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Draftsman, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    draftsmanStyle(draftsmanPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Draftsman: a fine pen on squared paper. A steady hand whose lines meet
/// square corners exactly, the emphasis drawn close, cross-hatching a little
/// open. Compact parts: 36 high keys, 40 high fields, a 16 checkbox and a 40
/// by 22 switch.
SketchThemeData draftsmanStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.fineliner,
  paper: const SketchPaper.grid(gap: 16),
  effects: const SketchEffects(
    wobble: 0.35,
    overshoot: 0,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch(pattern: SketchHatchPattern.crossHatch, spacing: 1.3),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 36,
    smallButtonHeight: 32,
    fieldHeight: 40,
    tagHeight: 22,
    checkSide: 16,
    switchSize: Size(40, 22),
    switchThumb: 16,
    sliderThumb: 14,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Draftsman's graphite and drafting-blue inks on a pale film.
SketchColors draftsmanPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF7FB0F0) : const Color(0xFF1F5AA6),
  ).copyWith(
    paper: night ? const Color(0xFF15191D) : const Color(0xFFF4F6F3),
    surface: night ? const Color(0xFF1A1F24) : const Color(0xFFFAFBF9),
    hairline: night ? const Color(0xFF27313B) : const Color(0xFFDCE3E6),
    pencil: night ? const Color(0xFFA9B4BF) : const Color(0xFF3D4650),
  );
}
```
