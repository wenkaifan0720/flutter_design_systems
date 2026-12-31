# Pocket calculator, a preset of Appliance

Like a pocket calculator: grey-beige plastic, round buttons, square lamps and an e-ink display.

- Design system: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## What it changes

- Surface: Grain → Satin
- Lamps: Dot → Square
- Display: LCD → E-ink

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ApplianceApp` the settings that `main` gives it.

```dart
// Pocket calculator, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    calculatorStyle(calculatorColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Pocket calculator: satin plastic, round keys, fine parting lines, square
/// lamps, an e-ink readout.
ApplianceThemeData calculatorStyle(ApplianceColors colors) =>
    ApplianceThemeData(
      colors: colors,
      texture: const ApplianceTexture(kind: ApplianceTextureKind.satin),
      moulding: const ApplianceMoulding(seamWidth: 1),
      lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
      display: ApplianceDisplayKind.eInk,
      buttonStyle: ApplianceButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
      filledButtonStyle: ApplianceButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
      iconButtonStyle: ApplianceIconButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
    );

/// Pocket calculator's colours: putty plastic and a teal signal.
ApplianceColors calculatorColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE6DCC4),
  signal: const Color(0xFF0E8794),
);
```
