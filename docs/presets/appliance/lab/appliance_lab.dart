// Lab bench, a preset of Appliance.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    labStyle(labColors(brightness));

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Lab bench: smooth plastic, tighter corners, ring lamps, compact controls.
ApplianceThemeData labStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(0.75),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring),
);

/// Lab bench's colours: cool-white plastic and a cobalt signal.
ApplianceColors labColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE3EAF2),
  signal: const Color(0xFF2160D6),
);
