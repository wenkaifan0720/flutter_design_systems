// Vivid, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark(effects: PolariscopeEffects.vivid)
    : PolariscopeThemeData.light(effects: PolariscopeEffects.vivid);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
