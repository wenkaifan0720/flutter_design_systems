# Deco office, a preset of Art Deco

For work, with the least ornament: dark grey and silver-grey, plain lines, square corners and no animation.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## What it changes

- Heading typeface: Marcellus → Inter
- Typeface: Jost → Inter
- Button height: 44 px → 40 px
- Frame: ribbed → plain
- Corner shape: setback → notch
- After a title: speed lines → none

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LacquerApp` the settings that `main` gives it.

```dart
// Deco office, a preset of Art Deco.
// Add the package first: flutter pub add lacquer_ui
// It sets its words in Inter: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) => decoOffice(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Deco office: the quietest lacquer, for tools. Slate lacquer and pewter
/// on graphite, words in Inter, plain strings, no trim and no rule, one
/// square notch at each corner, a press that shades without polishing,
/// every spring snapped, compact; small square-ended switches (36 by 20)
/// and choices of 18 by 40 controls.
LacquerThemeData decoOffice(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF17191C) : const Color(0xFFECECE8),
    metal: night ? const Color(0xFFA9A291) : const Color(0xFF625C4E),
    lacquer: night ? const Color(0xFF45556A) : const Color(0xFF34404E),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    density: RawDensity.compact,
    ornament: LacquerOrnament.plain.copyWith(step: LacquerStep.notch),
  ).copyWith(
    motion: LacquerMotion.off,
    metrics: const LacquerMetrics(
      controlHeight: 40,
      chipHeight: 28,
      checkbox: 18,
      radio: 18,
      switchTrack: Size(36, 20),
      knob: 14,
    ),
    switchStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    ),
  );
}
```
