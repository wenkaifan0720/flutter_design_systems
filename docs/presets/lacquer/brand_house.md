# Brand house, a preset of Art Deco

Dark green lacquer and gold, with other typefaces, another pattern along the edges and a wider main button.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## What it changes

- Heading typeface: Marcellus → Playfair Display
- Typeface: Jost → Inter
- Button height: 44 px → 48 px
- Frame: Ribbed → Stepped
- Checkbox size: 22 px → 24 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LacquerApp` the settings that `main` gives it.

```dart
// Brand house, a preset of Art Deco.
// Add the package first: flutter pub add lacquer_ui
// It sets its headings in Playfair Display: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf
// It sets its words in Inter: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) => brandHouse(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Brand house: a brand's green, its text face (Inter) and its display
/// face (Playfair Display), bundled by the app as any font is; a setback
/// fret round the panels; 48 controls with a main button wider than the
/// rest; square checkboxes of 24 rimmed in the brand's green.
LacquerThemeData brandHouse(Brightness brightness) {
  final night = brightness == Brightness.dark;
  const metrics = LacquerMetrics(
    controlHeight: 48,
    chipHeight: 34,
    checkbox: 24,
    radio: 24,
    switchTrack: Size(52, 28),
  );
  final theme = LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF0F1513) : const Color(0xFFF2F0EA),
    metal: night ? const Color(0xFFC4A766) : const Color(0xFF6E5A2C),
    lacquer: night ? const Color(0xFF2A7457) : const Color(0xFF1D5A43),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    ornament: const LacquerOrnament(frame: LacquerFrame.stepped),
  );
  return theme.copyWith(
    metrics: metrics,
    primaryButtonStyle: LacquerStyle(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 34, vertical: 8),
      ),
      minimumSize: WidgetStatePropertyAll(Size(176, metrics.controlHeight)),
    ),
    checkboxStyle: LacquerStyle(
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      side: WidgetStatePropertyAll(
        BorderSide(color: theme.colors.lacquer, width: 2),
      ),
    ),
  );
}
```
