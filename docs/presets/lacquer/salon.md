# Salon, a preset of Art Deco

The richest one: dark red lacquer and gold, a pattern around every panel, and everything a little larger.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## What it changes

- Corner size: 12 px → 14 px
- Heading typeface: Marcellus → Playfair Display
- Button height: 44 px → 52 px
- Frame: ribbed → Greek key
- Checkbox size: 22 px → 26 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LacquerApp` the settings that `main` gives it.

```dart
// Salon, a preset of Art Deco.
// Add the package first: flutter pub add lacquer_ui
// It sets its headings in Playfair Display: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) => salon(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Salon: a grand room. Oxblood lacquer and gold on warm ebony in dark mode,
/// on parchment in light mode; a Greek key round every panel and the rich trim;
/// titles in Playfair Display; everything a size up (52 controls, 26
/// choices, a 58 by 32 switch), a gold rim of 2 round each choice and the
/// deepest setback the look allows.
LacquerThemeData salon(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final theme = LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF17100C) : const Color(0xFFF1E8D8),
    metal: night ? const Color(0xFFD2AC5C) : const Color(0xFF7C5A1E),
    lacquer: night ? const Color(0xFF8E2620) : const Color(0xFF7A1E1A),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 1,
        small: 2,
        medium: 14,
        large: 18,
        extraLarge: 22,
      ),
    ),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.meander,
      trim: LacquerTrim.rich,
    ),
  );
  final rim = LacquerStyle(
    side: WidgetStatePropertyAll(
      BorderSide(color: theme.colors.metal, width: 2),
    ),
  );
  return theme.copyWith(
    metrics: const LacquerMetrics(
      controlHeight: 52,
      chipHeight: 36,
      checkbox: 26,
      radio: 26,
      switchTrack: Size(58, 32),
      knob: 26,
    ),
    checkboxStyle: rim,
    radioStyle: rim,
  );
}
```
