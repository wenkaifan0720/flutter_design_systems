# Square, a preset of HyperOS

Black and white, with square corners, solid bars and no glass.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## What it changes

- Corner radius: 100% → 0%
- Navigation bar: floating → fixed
- Glass: clear → solid
- Pressed: sinks and tilts → stays

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HyperApp` the settings that `main` gives it.

```dart
// Square, a preset of HyperOS.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: squareTheme(Brightness.light),
    darkTheme: squareTheme(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Black on white, as if printed: square corners, grey cards on a white page,
/// nothing that floats, bends or tilts.
HyperThemeData squareTheme(Brightness brightness, {Color? accent}) {
  final isDark = brightness == Brightness.dark;
  final ink = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  final colors = isDark
      ? HyperColors.dark.copyWith(
          accent: ink,
          onAccent: const Color(0xFF000000),
          switchOn: ink,
          card: const Color(0xFF1C1C1C),
        )
      : HyperColors.light.copyWith(
          page: const Color(0xFFFFFFFF),
          card: const Color(0xFFF2F2F2),
          fill: const Color(0xFFEBEBEB),
          button: const Color(0xFFEBEBEB),
          fillOnCard: const Color(0xFFE2E2E2),
          buttonOnCard: const Color(0xFFE2E2E2),
          track: const Color(0xFFDCDCDC),
          off: const Color(0xFFD2D2D2),
          rule: const Color(0xFFD8D8D8),
          label: const Color(0xFF666666),
          accent: ink,
        );
  final base = isDark ? HyperThemeData.dark() : HyperThemeData.light();
  return base.copyWith(
    colors: colors,
    textTheme: HyperTextTheme.from(colors),
    bar: HyperBarPlace.fixed,
    feel: HyperFeel.standard.copyWith(
      accent: accent,
      corners: 0,
      smooth: 0,
      give: HyperGive.none,
      press: 2,
      lift: 0,
      glass: HyperGlass.off,
    ),
  );
}
```
