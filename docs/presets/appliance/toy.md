# Toy radio, a preset of Appliance

Like a child’s radio: yellow plastic with a rough surface, violet as the accent, the roundest corners and smooth knobs.

- Design system: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## What it changes

- Corner radius: 10 px → 14 px
- Surface: Grain → Stippled
- Lamps: Dot → Pill
- Knobs: Knurled → Smooth

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ApplianceApp` the settings that `main` gives it.

```dart
// Toy radio, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    toyStyle(toyColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Toy radio: stippled plastic, the roundest corners, pill lamps, smooth
/// knobs marked with a dot.
ApplianceThemeData toyStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  texture: const ApplianceTexture(kind: ApplianceTextureKind.stipple),
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.4),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.pill),
  knob: const ApplianceKnobStyle(
    form: ApplianceKnobForm.smooth,
    mark: ApplianceKnobMark.dot,
  ),
);

/// Toy radio's colours: buttercup plastic (in light mode each part at its own
/// tone in the buttercup, more of its colour than `finish` gives) and a violet
/// signal.
ApplianceColors toyColors(Brightness brightness) {
  const buttercup = Color(0xFFFFD34D);
  final colors = ApplianceColors.from(
    brightness: brightness,
    finish: buttercup,
    signal: const Color(0xFF6B45D8),
  );
  if (brightness == Brightness.dark) return colors;
  final plastic = RawHct.fromColor(buttercup).withChroma(34);
  Color at(Color c) => plastic.withTone(RawHct.fromColor(c).tone).toColor();
  return colors.copyWith(
    housingTop: at(colors.housingTop),
    housingBottom: at(colors.housingBottom),
    surface: at(colors.surface),
    well: at(colors.well),
    trough: at(colors.trough),
    keyTop: at(colors.keyTop),
    keyBottom: at(colors.keyBottom),
    keyDownTop: at(colors.keyDownTop),
    keyDownBottom: at(colors.keyDownBottom),
  );
}
```
