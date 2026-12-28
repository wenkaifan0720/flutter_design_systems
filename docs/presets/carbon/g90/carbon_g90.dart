// Gray 90, a preset of IBM Carbon.
// Add the package first: flutter pub add carbon_ui
import 'package:carbon_ui/carbon_ui.dart';

CarbonThemeData themeFor(Brightness brightness) =>
    CarbonThemeData(colors: g10Palette(brightness));

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    brightness: Brightness.dark,
    home: const Center(child: Text('Hello')),
  ),
);

/// Gray 10 in light mode and Gray 90 in dark mode.
CarbonColors g10Palette(Brightness brightness) =>
    brightness == Brightness.light ? CarbonColors.g10 : CarbonColors.g90;
