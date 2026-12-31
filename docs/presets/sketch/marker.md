# Marker, a preset of Sketch

Like a felt marker on white paper: broad lines that you can see through, flat fills, round corners and large controls.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Corner radius: Square → 10 px
- Line thickness: 100% → 190%
- Line wobble: 100% → 60%
- Fill: Hatched → Flat
- Button height: 44 px → 48 px
- Lines past a corner: 100% → 40%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Marker, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    markerStyle(markerPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Marker: a felt marker on plain paper. A broad, see-through line in a
/// calmer hand, barely past its corners, the emphasis drawn close, flat
/// fills and round corners. Big friendly parts: 48 high keys, 52 high
/// fields, a 24 checkbox and a 56 by 32 switch.
SketchThemeData markerStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.marker,
  effects: const SketchEffects(
    wobble: 0.6,
    overshoot: 0.4,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.flat,
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 4,
      small: 6,
      medium: 10,
      large: 14,
      extraLarge: 16,
    ),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 48,
    smallButtonHeight: 40,
    fieldHeight: 52,
    tagHeight: 28,
    checkSide: 24,
    switchSize: Size(56, 32),
    switchThumb: 24,
    sliderThumb: 22,
    segmentedHeight: 44,
    chipHeight: 40,
  ),
);

/// Marker's black and red-orange inks on white.
SketchColors markerPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFF8A5B) : const Color(0xFFC2410C),
  ).copyWith(
    paper: night ? const Color(0xFF18181A) : const Color(0xFFFFFFFF),
    surface: night ? const Color(0xFF1E1E21) : const Color(0xFFFFFFFF),
    pencil: night ? const Color(0xFFE6E3DC) : const Color(0xFF2B2B2B),
    text: night ? const Color(0xFFF4F2EE) : const Color(0xFF161616),
  );
}
```
