# Tint, a preset of HyperOS

A page in a tint of the accent colour, under white cards with rounder corners.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## What it changes

- Corner radius: 100% → 130%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HyperApp` the settings that `main` gives it.

```dart
// Tint, a preset of HyperOS.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: tintTheme(Brightness.light),
    darkTheme: tintTheme(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The page in the accent's own colour, under white cards with rounder corners.
HyperThemeData tintTheme(Brightness brightness, {Color? accent}) {
  final isDark = brightness == Brightness.dark;
  final plain = isDark ? HyperColors.dark : HyperColors.light;
  final hue = accent ?? plain.accent;
  // The accent mixed into white, or in the dark look into black.
  Color tone(double share) => Color.lerp(
    isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
    hue,
    share,
  )!;
  final colors = isDark
      ? plain.copyWith(
          page: tone(0.16),
          card: tone(0.3),
          sheet: tone(0.24),
          cardOnSheet: tone(0.38),
          float: tone(0.28),
          menu: tone(0.32),
          fill: tone(0.3),
          fillOnCard: tone(0.42),
          fillOnSheet: tone(0.38),
          button: tone(0.34),
          buttonOnCard: tone(0.46),
          rule: tone(0.42),
        )
      : plain.copyWith(
          page: tone(0.2),
          sheet: tone(0.14),
          fill: tone(0.32),
          fillOnCard: tone(0.12),
          fillOnSheet: tone(0.26),
          button: tone(0.34),
          buttonOnCard: tone(0.14),
          off: tone(0.24),
          track: tone(0.14),
          rule: tone(0.18),
          hint: Color.lerp(hue, const Color(0xFF555555), 0.6),
          label: Color.lerp(hue, const Color(0xFF000000), 0.45),
        );
  final base = isDark ? HyperThemeData.dark() : HyperThemeData.light();
  return base.copyWith(
    colors: colors,
    textTheme: HyperTextTheme.from(colors),
    feel: HyperFeel.standard.copyWith(accent: accent, corners: 1.3),
  );
}
```
