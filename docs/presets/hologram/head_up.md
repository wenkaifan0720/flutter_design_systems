# Head-up display, a preset of Hologram

Like the display in a pilot’s windscreen: one thin green line, square corners and nothing filled.

- Design system: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md)
- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`

## What it changes

- Typeface: Sora → B612
- Corner radius: 14 px → 0 px
- Light lines: Normal → Off
- Glow: 100% → 60%
- Depth: 100% → 0%
- Light at the lower edge: 100% → 0%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HologramApp` the settings that `main` gives it.

```dart
// Head-up display, a preset of Hologram.
// Add the package first: flutter pub add hologram_ui
// It sets everything in B612: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/assets/fonts/B612.ttf
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(Brightness brightness) => headUpDisplay(brightness);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Head-up display in light or dark mode, in its own green or in [colors].
HologramThemeData headUpDisplay(
  Brightness brightness, {
  HologramColors? colors,
}) {
  final c = colors ?? headUpColors(brightness);
  final text = HologramTextTheme.from(
    c,
    typeface: const RawTypeface(family: 'B612', capHeight: .75),
  );
  // One stroke for every word, as the lines have one.
  TextStyle even(TextStyle style, {double tracking = 0}) =>
      style.copyWith(fontWeight: FontWeight.w400, letterSpacing: tracking);
  return HologramThemeData(
    colors: c,
    textTheme: HologramTextTheme(
      typeface: text.typeface,
      display: even(text.display),
      headline: even(text.headline),
      title: even(text.title),
      heading: even(text.heading, tracking: .4),
      body: text.body,
      bodyStrong: even(text.bodyStrong),
      secondary: text.secondary,
      label: even(text.label, tracking: .4),
      labelSmall: even(text.labelSmall, tracking: .4),
      caption: text.caption,
      figure: even(text.figure),
    ),
    effects: const HologramEffects(
      raster: 0,
      fill: 0,
      rise: 0,
      bloom: .6,
      depth: 0,
      outline: 0,
    ),
    controlRadius: 0,
    panelRadius: 0,
    cardStyle: const RawStyle(
      sideColor: WidgetStatePropertyAll(Color(0x00000000)),
      borderRadius: WidgetStatePropertyAll(BorderRadius.zero),
    ),
    // The chosen name stands on the bare glass, so it keeps the words' own ink.
    segmentedStyle: _named(c),
    toggleGroupStyle: _named(c),
    iconButtonStyle: _square,
    menuStyle: _square,
    popoverStyle: _square,
    dialogStyle: _square,
    sheetStyle: _square,
    actionSheetStyle: _square,
    commandPaletteStyle: _square,
  );
}

RawStyle _named(HologramColors c) => RawStyle(
  foregroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? c.ink : null,
  ),
);

const _square = RawStyle(
  borderRadius: WidgetStatePropertyAll(BorderRadius.zero),
);

/// Head-up display's green: light on dark glass, or ink on a pale sky.
HologramColors headUpColors(Brightness brightness) {
  if (brightness == Brightness.dark) {
    const line = Color(0xFF4BFF8A);
    const bright = Color(0xFFD9FFE6);
    return HologramColors.dark(hue: 150).copyWith(
      room: const Color(0xFF05080A),
      panel: const Color(0xFF05080A),
      light: line,
      core: bright,
      ink: const Color(0xFF8CFFB4),
      inkMuted: const Color(0xFF45D67A),
      inkFaint: const Color(0xFF36A862),
      onSolid: const Color(0xFF05080A),
      info: line,
      success: line,
      warning: bright,
      danger: bright,
      infoCore: bright,
      successCore: bright,
      warningCore: bright,
      dangerCore: bright,
    );
  }
  const line = Color(0xFF0B4A2B);
  const pale = Color(0xFFBFD9CB);
  return HologramColors.light(
    hue: 150,
    style: HologramLightModeStyle.ink,
  ).copyWith(
    room: const Color(0xFFDCE8F0),
    panel: const Color(0xFFDCE8F0),
    light: line,
    core: pale,
    ink: const Color(0xFF083A21),
    inkMuted: const Color(0xFF2B5B44),
    inkFaint: const Color(0xFF446A58),
    onSolid: const Color(0xFFF2FAFF),
    info: line,
    success: line,
    warning: line,
    danger: line,
    infoCore: pale,
    successCore: pale,
    warningCore: pale,
    dangerCore: pale,
  );
}
```
