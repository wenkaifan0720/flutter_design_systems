# Notebook, a preset of Sketch

Like a school notebook: lined paper with a margin, ballpoint, and cards with a hatched shadow.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Line thickness: 100% → 85%
- Line curve: 0% → 100%
- Paper: Plain → Ruled
- Button height: 44 px → 40 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Notebook, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    notebookStyle(notebookPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Notebook: a school notebook. Ruled lines 28 apart and a margin line, a
/// ballpoint, lines that bow along their length, steep hachures, and cards,
/// dialogs, sheets, menus and toasts casting a hatched shadow. Slimmer
/// parts: 40 high keys, 44 high fields, an 18 checkbox and a 46 by 26
/// switch.
SketchThemeData notebookStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.ruled(gap: 28, margin: 56),
  effects: const SketchEffects(bowing: 1, hatch: SketchHatch(angle: 60)),
  shadow: const SketchShadow(
    offset: Offset(4, 5),
    hatch: SketchHatch(spacing: 1.2),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 40,
    smallButtonHeight: 32,
    fieldHeight: 44,
    checkSide: 18,
    switchSize: Size(46, 26),
    switchThumb: 18,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Notebook's blue ink on cream, its rules a pale blue.
SketchColors notebookPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8EA9F5) : const Color(0xFF2B59C3),
  ).copyWith(
    paper: night ? const Color(0xFF1A1C22) : const Color(0xFFFDFBF3),
    hairline: night ? const Color(0xFF2E3A52) : const Color(0xFFBFD3EA),
  );
}
```
