# Clean room, a preset of Cyberpunk

A lab console: square corners, a heavier line, no HUD layers.

- Design system: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md)
- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`

## What it changes

- Corner cuts: 10 px → square
- Grid: lines → none
- Line weight: 1 px → 1.5 px
- Chosen: filled → in brackets
- Focus: pips → outline
- Hazard stripes: on → off

## Its code

It runs as it is; in an app of your own, give the same settings to `CyberdeckApp`.

```dart
// Clean room, a preset of Cyberpunk.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    cleanRoomStyle(cleanRoomPalette(brightness));

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Clean room: a lab console. Square corners, a heavier line, no grid and
/// no HUD layers, capitals half condensed and lightly tracked, an outline for
/// the focus and brackets for the selection. A 22 radio and a slim 50 by 22
/// switch.
CyberdeckThemeData cleanRoomStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(condensed: 0.5, tracking: 0.6),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    stroke: 1.5,
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
  ),
  effects: CyberdeckEffects.plain,
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.bracket,
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(50, 22)),
  ),
);

/// Clean room's clear blue and steel inks.
CyberdeckColors cleanRoomPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF7CCBFF) : const Color(0xFF005F96),
    line: night ? const Color(0xFFA9B8C6) : const Color(0xFF4F6070),
  );
}
```
