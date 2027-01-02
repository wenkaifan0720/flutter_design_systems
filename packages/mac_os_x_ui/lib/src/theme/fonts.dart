import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with this package's typeface; null when the app has it itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? macOsXFontPackage = 'mac_os_x_ui';

/// This package's typeface.
const String macOsXFontFamily = 'MacOsX Sans';

/// Loads this package's typeface in a widget test, which otherwise draws its test
/// font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself.
Future<void> macOsXLoadFonts() {
  const package = macOsXFontPackage;
  const folder = package == null ? '' : 'packages/$package/';
  return rawLoadFonts({
    '$folder$macOsXFontFamily': [
      for (final weight in [400, 700])
        '${folder}assets/fonts/MacOsXSans-$weight.ttf',
    ],
  });
}
