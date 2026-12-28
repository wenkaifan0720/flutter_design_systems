// Gray 100, a preset of IBM Carbon.
// Add the package first: flutter pub add carbon_ui
import 'package:carbon_ui/carbon_ui.dart';

CarbonThemeData themeFor(Brightness brightness) =>
    CarbonThemeData(colors: whitePalette(brightness));

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    brightness: Brightness.dark,
    home: const Center(child: Text('Hello')),
  ),
);

/// White in light mode and Gray 100 in dark mode (the look as it ships).
CarbonColors whitePalette(Brightness brightness) =>
    brightness == Brightness.light ? CarbonColors.white : CarbonColors.g100;
