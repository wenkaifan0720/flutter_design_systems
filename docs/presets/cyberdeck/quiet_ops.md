# Quiet ops, a preset of Cyberpunk

Calm: small cut corners, a faint grid of dots, and labels that aren’t in capitals.

- Design system: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md)
- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`

## What it changes

- Corner cut: 10 px → 4 px
- Grid: lines → dots
- Selected: filled → underlined
- Focus: pips → outline
- Hazard stripes: on → off
- Control size: standard → a little closer

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CyberdeckApp` the settings that `main` gives it.

```dart
// Quiet ops, a preset of Cyberpunk.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    quietOpsStyle(quietOpsPalette(brightness));

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Quiet ops: a calm operations desk. Small cuts on every corner, a faint dot
/// grid and no brackets, traces, tape or ticks, words as written and barely
/// condensed, an underline for the selection and an outline for the focus.
/// Slender parts: 40 high controls, an 18 checkbox, a 20 radio and a 42 by
/// 22 switch.
CyberdeckThemeData quietOpsStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(capitals: false, condensed: 0.4),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 3,
      medium: 4,
      large: 6,
      extraLarge: 8,
    ),
  ),
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.dots,
      strength: 0.6,
      nodes: false,
      bay: false,
    ),
    frameBrackets: false,
    connectors: false,
    hazardStripes: false,
    rulerTicks: false,
  ),
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.underline,
  density: RawDensity.comfortable,
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(18)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(42, 22)),
  ),
);

/// Quiet ops' sage and slate inks.
CyberdeckColors quietOpsPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF8FD3B6) : const Color(0xFF2E6E58),
    line: night ? const Color(0xFF8FB0CF) : const Color(0xFF3C6488),
  );
}
```
