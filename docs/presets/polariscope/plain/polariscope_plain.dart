// Plain, a preset of Polariscope.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark(effects: PolariscopeEffects.plain)
    : PolariscopeThemeData.light(effects: PolariscopeEffects.plain);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
