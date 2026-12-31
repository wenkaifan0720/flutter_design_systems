# Retro, a preset of Keycap

Like an early computer: tall beige keys with round tops in a grey-beige case, and labels at the top of a key.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## What it changes

- Corner radius: 8 px → 4 px
- Top of the keys: hollow → dished
- Light: around the key → off
- Label position: centred → in the corner
- Grain: 0% → 60%
- Control size: standard → roomy

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `KeycapApp` the settings that `main` gives it.

```dart
// Retro, a preset of Keycap.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    retroStyle(retroPalette(brightness), brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Retro: tall round-topped caps with their words at the top's start, a
/// matte grain, small corners and no backlight. Tall parts: 52 high keys, a
/// 26 checkbox and radio and a 60 by 30 switch.
KeycapThemeData retroStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: const RawDensity(vertical: 1),
      profile: KeycapProfile.sa,
      legend: KeycapLegendPlacement.topStart,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(60, 30)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 3,
          small: 4,
          medium: 6,
          large: 8,
          extraLarge: 8,
        ),
      ),
    );

/// Retro's early computer: beige letter keys, warm grey modifiers and a
/// brick-red key in a putty case.
KeycapColors retroPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE07A5F) : const Color(0xFFB4452F),
    alpha: const Color(0xFFE9DFC8),
    modifier: const Color(0xFF8C8478),
    background: night ? const Color(0xFF2A2722) : const Color(0xFFD6CCB5),
  );
}
```
