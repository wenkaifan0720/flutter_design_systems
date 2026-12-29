# Brushed, a preset of Streamline

Brushed aluminium: grey satin panels, small corners, no ornament and one signal colour.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## What it changes

- Chrome: mirror → satin
- Reflection: 50% → 0%
- Lamp: 100% → 40%
- Ornament: on → off
- Main colour: #ae2529 → #c63f0a

## Its code

It runs as it is; in an app of your own, give the same settings to `StreamlineApp`.

```dart
// Brushed, a preset of Streamline.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brushedStyle(brushedColors(brightness));

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Brushed: satin metal that reflects nothing, no ornament, a low lamp,
/// slimmer bezels, and corners of 8 on every key in place of round ends.
StreamlineThemeData brushedStyle(StreamlineColors colors) {
  const small = StreamlineStyle(
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(8))),
  );
  return StreamlineThemeData(
    colors: colors,
    effects: StreamlineEffects.standard.copyWith(
      finish: StreamlineFinish.satin,
      reflection: 0,
      glossReflection: 0,
      ornament: false,
      lampGlow: 0.4,
    ),
    shapes: const StreamlineShapes().copyWith(
      field: 6,
      card: 10,
      menu: 8,
      row: 6,
      dialog: 10,
      bezel: 1.4,
    ),
    buttonStyle: small,
    primaryButtonStyle: small,
    iconButtonStyle: small,
    chromeButtonStyle: small,
    chipStyle: small,
    fabStyle: small,
  );
}

/// Brushed's pale grey panels in light mode and graphite in dark mode, each
/// with one orange for what matters.
StreamlineColors brushedColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const StreamlineColors.dark().copyWith(
        page: const Color(0xFF141618),
        enamel: const Color(0xFF24272B),
        well: const Color(0xFF070809),
        slot: const Color(0xFF0D0F11),
        dial: const Color(0xFF1A1D20),
        ink: const Color(0xFFEBEDEF),
        inkSoft: const Color(0xFFA4AAB1),
        engraved: const Color(0xFFDFE2E5),
        chrome: const Color(0xFF85888C),
        accent: const Color(0xFFFF7A1F),
        onAccent: const Color(0xFF1A0F06),
        neutral: const Color(0xFF8C939B),
        onNeutral: const Color(0xFF101214),
        lamp: const Color(0xFFFFB066),
        lampCore: const Color(0xFFFFB066),
        teal: const Color(0xFF8995A2),
        cream: const Color(0xFFB4BBC3),
        highlight: const Color(0xFFD5DAE0),
        scrim: const Color(0xC00B0C0E),
      )
    : const StreamlineColors.light().copyWith(
        page: const Color(0xFFCDD1D5),
        enamel: const Color(0xFFE3E6E9),
        well: const Color(0xFF26292D),
        slot: const Color(0xFF3A3F45),
        dial: const Color(0xFFF3F4F6),
        ink: const Color(0xFF1B1E22),
        inkSoft: const Color(0xFF50565D),
        engraved: const Color(0xFF24282D),
        accent: const Color(0xFFC63F0A),
        onAccent: const Color(0xFFFFFFFF),
        neutral: const Color(0xFFC3C8CE),
        onNeutral: const Color(0xFF1B1E22),
        teal: const Color(0xFF66727F),
        cream: const Color(0xFFD9DDE1),
        red: const Color(0xFFC63F0A),
        scrim: const Color(0x7A24282D),
      );
```
