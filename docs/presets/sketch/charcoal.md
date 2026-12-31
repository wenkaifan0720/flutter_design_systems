# Charcoal, a preset of Sketch

Charcoal on tinted paper, or white chalk on black in dark mode, with soft broad lines.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Line thickness: 100% → 160%
- Line wobble: 100% → 80%
- Lines past a corner: 100% → 60%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Charcoal, a preset of Sketch.
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    charcoalStyle(charcoalPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own blue ink.
SketchColors sketchPalette(Brightness brightness) =>
    SketchThemeData.of(brightness).colors;

/// Charcoal: a stick of charcoal in a loose hand. Soft broad lines a little
/// steadier than the pencil's, the emphasis drawn close, and an open hatch
/// that lets the paper through.
SketchThemeData charcoalStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.charcoal,
  effects: const SketchEffects(
    wobble: 0.8,
    overshoot: 0.6,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.sparse,
  ),
);

/// Charcoal's black on toned paper with a red chalk for the accent; in dark
/// mode white chalk on black paper.
SketchColors charcoalPalette(Brightness brightness) {
  final own = sketchPalette(brightness);
  return brightness == Brightness.dark
      ? own.copyWith(
          paper: const Color(0xFF1B1A19),
          surface: const Color(0xFF242321),
          raised: const Color(0xFF302E2B),
          sunk: const Color(0xFF131211),
          pencil: const Color(0xFFE9E4DA),
          text: const Color(0xFFF4F0E8),
          textMuted: const Color(0xFFBDB5A8),
          accent: const Color(0xFFE8A07C),
          onAccent: const Color(0xFF231108),
        )
      : own.copyWith(
          paper: const Color(0xFFD9CDB8),
          surface: const Color(0xFFE4DAC8),
          raised: const Color(0xFFEFE8DA),
          sunk: const Color(0xFFCDC0A9),
          pencil: const Color(0xFF2A2622),
          text: const Color(0xFF1E1A17),
          textMuted: const Color(0xFF4F463C),
          accent: const Color(0xFF7A2E1D),
          onAccent: const Color(0xFFFBF4E8),
        );
}
```
