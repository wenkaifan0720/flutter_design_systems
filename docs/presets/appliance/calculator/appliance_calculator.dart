// Pocket calculator, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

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
