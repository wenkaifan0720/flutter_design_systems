# Compact, a preset of HyperOS

Corners half as round, compact controls and a bar that stays in its place.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## What it changes

- Corners: 100% → 50%
- Controls: standard → compact
- Bar: floating → fixed
- Pressed: gives way → stays

## Its code

It runs as it is; in an app of your own, give the same settings to `HyperApp`.

```dart
// Compact, a preset of HyperOS.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';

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
