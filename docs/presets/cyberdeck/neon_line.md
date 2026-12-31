# Neon line, a preset of Cyberpunk

Like neon tubes in dark mode: glowing edges, brackets at the corners of cards, and a grid of hexagons under thin lines.

- Design system: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md)
- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`

## What it changes

- Grid: Lines → Hex
- Line style: Solid → Glow
- Selected: Filled → Underlined
- Control size: Standard → Roomy

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CyberdeckApp` the settings that `main` gives it.

```dart
// Neon line, a preset of Cyberpunk.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    neonLineStyle(neonLinePalette(brightness));

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Neon line: lit tubes after dark. Glowing edges, cards held by their
/// corner brackets alone, a hex grid under scanlines and an underline for the
/// selection. 48 high controls, a 24 checkbox, a 26 radio and a 58 by 30
/// switch.
CyberdeckThemeData neonLineStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  lineStyle: CyberdeckLineStyle.glow,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.hex,
      strength: 0.7,
      nodes: false,
      scanlines: true,
    ),
    connectors: false,
  ),
  selection: CyberdeckSelection.underline,
  cardStyle: CyberdeckStyle(
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder.from(
        cyberdeckShapeScheme.corners.border(RawCorner.large),
        line: CyberdeckLineStyle.brackets,
      ),
    ),
  ),
  density: const RawDensity(vertical: 1),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(24)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(26)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(58, 30)),
  ),
);

/// Neon line's magenta and violet inks, on a violet black in dark mode.
CyberdeckColors neonLinePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final inks = CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFFFF3BD8) : const Color(0xFFB0168F),
    line: night ? const Color(0xFFB98BFF) : const Color(0xFF6A2BD9),
  );
  return night
      ? inks.copyWith(
          background: const Color(0xFF09050F),
          surface: const Color(0xFF120A1E),
        )
      : inks;
}
```
