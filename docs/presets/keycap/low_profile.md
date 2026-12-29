# Low profile, a preset of Keycap

A laptop's flat keys in a silver case, a green key and, in dark mode, every legend lit through in white.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## What it changes

- Corners: 12 px → 14 px
- Key tops: hollow → flat
- Light: round the key → through the letters
- Sheen: 0% → 70%

## Its code

It runs as it is; in an app of your own, give the same settings to `KeycapApp`.

```dart
// Low profile, a preset of Keycap.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    lowProfileStyle(lowProfilePalette(brightness), brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Low profile: a laptop's flat keys, a gloss, rounder corners and every
/// legend lit through. A 22 checkbox in a laptop key's smooth squircle, a 22
/// radio and a 50 by 26 switch.
KeycapThemeData lowProfileStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      profile: KeycapProfile.chiclet,
      finish: KeycapFinish.abs,
      backlight: const KeycapBacklight(
        mode: KeycapBacklightMode.legends,
        strength: 0.9,
      ),
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
        shape: WidgetStatePropertyAll(
          RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(7)),
          ),
        ),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(50, 26)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Low profile's laptop: white keys in a silver case in light mode, a graphite
/// one in dark mode, a green key and, in dark mode, a white light.
KeycapColors lowProfilePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final colors = KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF23864F) : const Color(0xFF1E8A4C),
    alpha: const Color(0xFFF4F5F7),
    background: night ? const Color(0xFF2B2E33) : const Color(0xFFE2E5E9),
  );
  return night ? colors.copyWith(backlight: const Color(0xFFFFFFFF)) : colors;
}
```
