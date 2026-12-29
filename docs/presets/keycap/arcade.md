# Arcade, a preset of Keycap

A gaming board, dark in light mode too: a magenta key and a magenta light through the legends.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## What it changes

- Corners: 12 px → 16 px
- Key tops: hollow → dished
- Light: round the key → through the letters
- Sheen: 0% → 70%
- Controls: standard → a little closer

## Its code

It runs as it is; in an app of your own, give the same settings to `KeycapApp`.

```dart
// Arcade, a preset of Keycap.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    arcadeStyle(arcadePalette(brightness), brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Arcade: a gaming board. Round-topped caps alike on every side, a gloss,
/// roomy controls; the light through every legend, and in dark mode in the seam
/// under every key, the accent key brightest. Big buttons: a 28 checkbox
/// rounded as an arcade button is, a 28 radio and a 64 by 32 switch.
KeycapThemeData arcadeStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapThemeData(
    colors: colors,
    density: RawDensity.comfortable,
    profile: KeycapProfile.dsa,
    finish: KeycapFinish.abs,
    backlight: KeycapBacklight(
      mode: night ? KeycapBacklightMode.full : KeycapBacklightMode.legends,
      strength: night ? 0.85 : 0.6,
      glow: KeycapGlow.seam,
    ),
    checkboxStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    radioStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
    ),
    switchStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size(64, 32)),
    ),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 12,
        medium: 16,
        large: 20,
        extraLarge: 24,
      ),
    ),
  );
}

/// Arcade's colours, its identity, dark in light and dark mode: charcoal caps
/// and black modifiers on a near-black case, a magenta key and a magenta
/// light.
KeycapColors arcadePalette(Brightness brightness) =>
    KeycapColors.from(
      brightness: Brightness.dark,
      accent: const Color(0xFFD81B7A),
    ).copyWith(
      background: const Color(0xFF121318),
      well: const Color(0xFF0B0C10),
      page: const Color(0xFF0F1014),
      pagePressed: const Color(0xFF1B1D23),
      pageSelected: const Color(0xFF26282F),
      panel: const Color(0xFF1D1F25),
      backlight: const Color(0xFFFF3FB4),
      alpha: const KeycapCapColors(
        top: Color(0xFF2B2D33),
        wall: Color(0xFF212328),
        front: Color(0xFF17181C),
        legend: Color(0xFFF2F3F6),
      ),
      modifier: const KeycapCapColors(
        top: Color(0xFF1A1B1F),
        wall: Color(0xFF141518),
        front: Color(0xFF0D0E10),
        legend: Color(0xFFD8DAE0),
      ),
    );
```
