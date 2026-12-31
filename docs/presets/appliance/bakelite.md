# Bakelite, a preset of Appliance

Like a radio of the 1940s: polished plastic, golden brown in light mode and dark brown in dark mode, with brass and round corners.

- Design system: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Based on: [Bevel](https://bevel-ui.vercel.app), MIT
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## What it changes

- Corner radius: 10 px → 14 px
- Surface: Grain → Smooth
- Lamps: Dot → Pill
- Display: LCD → Fluorescent
- Knobs: Knurled → Smooth

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ApplianceApp` the settings that `main` gives it.

```dart
// Bakelite, a preset of Appliance based on Bevel (MIT).
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    bakeliteStyle(bakeliteColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Bakelite: polished plastic without a grain, round shoulders, pill lamps,
/// smooth knobs with a line and a dial that glows (its colours give it a dark
/// glass in light mode too).
ApplianceThemeData bakeliteStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.4),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.pill),
  knob: const ApplianceKnobStyle(form: ApplianceKnobForm.smooth),
  display: ApplianceDisplayKind.vfd,
);

/// Bakelite's colours: butterscotch in light mode, walnut in dark mode.
ApplianceColors bakeliteColors(Brightness brightness) => _cast(
  brightness,
  top: const Color(0xFFDDA85C),
  bottom: const Color(0xFFCB9142),
  signal: const Color(0xFFC4401F),
  darkTop: const Color(0xFF3B1B12),
  darkBottom: const Color(0xFF2C120B),
  darkPlate: const Color(0xFF52291B),
);

/// A housing cast from [top] to [bottom] with ivory plates and brass, and in
/// dark mode the darker casting with its own plates and amber legends.
ApplianceColors _cast(
  Brightness brightness, {
  required Color top,
  required Color bottom,
  required Color signal,
  required Color darkTop,
  required Color darkBottom,
  required Color darkPlate,
}) {
  Color lit(Color c, double by) => Color.lerp(c, const Color(0xFFFFE9C9), by)!;
  Color dim(Color c, double by) => Color.lerp(c, const Color(0xFF140603), by)!;
  const amber = Color(0xFFFFC163);
  const brassLight = Color(0xFFE8C987), brassDark = Color(0xFFB08A45);
  if (brightness == Brightness.dark) {
    return ApplianceColors.dark.copyWith(
      housingTop: darkTop,
      housingBottom: darkBottom,
      surface: darkPlate,
      well: dim(darkTop, .35),
      trough: dim(darkTop, .2),
      slot: dim(darkBottom, .5),
      keyTop: lit(darkPlate, .16),
      keyBottom: lit(darkPlate, .06),
      keyDownTop: dim(darkPlate, .3),
      keyDownBottom: dim(darkPlate, .2),
      text: const Color(0xFFF6EAD0),
      textMuted: const Color(0xFFD9C6A4),
      textQuiet: const Color(0xFFBDA986),
      textDisabled: const Color(0xFF9A8768),
      signal: const Color(0xFFF2A73B),
      signalTop: const Color(0xFFFFC163),
      signalBottom: const Color(0xFFE09326),
      onSignal: const Color(0xFF241004),
      signalText: amber,
      focus: amber,
      lampOff: lit(darkPlate, .1),
      display: dim(darkBottom, .45),
      onDisplay: amber,
      displaySignal: const Color(0xFFFF9A52),
      metalLight: brassLight,
      metalDark: brassDark,
    );
  }
  return ApplianceColors.light.copyWith(
    housingTop: top,
    housingBottom: bottom,
    surface: const Color(0xFFFBF1DA),
    well: const Color(0xFFFFF9EA),
    trough: const Color(0xFFE9D9B6),
    slot: const Color(0xFF3A1D10),
    keyTop: const Color(0xFFFFF8E8),
    keyBottom: const Color(0xFFF0E2C2),
    keyDownTop: const Color(0xFFDFCDA6),
    keyDownBottom: const Color(0xFFE6D6B2),
    text: const Color(0xFF2A150B),
    textMuted: const Color(0xFF452A1B),
    textQuiet: const Color(0xFF6B4E3A),
    signal: signal,
    signalTop: lit(signal, .14),
    signalBottom: dim(signal, .14),
    onSignal: const Color(0xFFFFF3DF),
    signalText: dim(signal, .4),
    focus: dim(signal, .15),
    lampOff: const Color(0xFFD8C69F),
    display: const Color(0xFF2B1208),
    onDisplay: amber,
    displaySignal: const Color(0xFFFF9A52),
    metalLight: brassLight,
    metalDark: brassDark,
  );
}
```
