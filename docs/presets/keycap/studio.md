# Studio, a preset of Keycap

A quiet desk: a graphite key among warm-white caps on a stone case, wide low caps, no backlight.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## What it changes

- Corners: 12 px → 14 px
- Key tops: hollow → dished
- Light: round the key → off
- Grain: 0% → 60%
- Controls: standard → a little closer

## Its code

It runs as it is; in an app of your own, give the same settings to `KeycapApp`.

```dart
// Studio, a preset of Keycap.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    studioStyle(studioPalette(brightness), brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Studio: a quiet desk. Wide, low caps with a shallow bowl, a fine matte
/// grain, smooth continuous corners and no backlight. Slender parts: 44 high
/// keys, a 22 checkbox and radio and a 48 by 24 switch.
KeycapThemeData studioStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: RawDensity.comfortable,
      profile: KeycapProfile.xda,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(48, 24)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          style: RawCornerStyle.continuous,
          extraSmall: 7,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Studio's graphite key among warm-white caps on a stone case.
KeycapColors studioPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFD8D2C6) : const Color(0xFF34373C),
    alpha: const Color(0xFFF4EFE6),
    modifier: const Color(0xFFB9B2A6),
    background: night ? const Color(0xFF25231F) : const Color(0xFFD8D2C6),
  );
}
```
