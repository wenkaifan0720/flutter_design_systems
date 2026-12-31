# Compact, a preset of HyperOS

Corners half as round, lower controls and a bar that is fixed to the bottom edge.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## What it changes

- Corner radius: 100% → 50%
- Control size: Standard → Compact
- Navigation bar: Floating → Fixed
- Pressed: Sinks and tilts → Stays

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HyperApp` the settings that `main` gives it.

```dart
// Compact, a preset of HyperOS.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: compactTheme(Brightness.light),
    darkTheme: compactTheme(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// More on a screen, for an app of lists and tables: small corners, lower rows
/// and controls, and a bar that stands at the foot from side to side.
HyperThemeData compactTheme(Brightness brightness, {Color? accent}) {
  final feel = HyperFeel.standard.copyWith(
    accent: accent,
    corners: 0.5,
    give: HyperGive.none,
  );
  return brightness == Brightness.dark
      ? HyperThemeData.dark(
          feel: feel,
          density: RawDensity.compact,
          bar: HyperBarPlace.fixed,
        )
      : HyperThemeData.light(
          feel: feel,
          density: RawDensity.compact,
          bar: HyperBarPlace.fixed,
        );
}
```
