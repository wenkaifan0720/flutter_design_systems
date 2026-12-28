// Civic as it ships.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) =>
    CivicThemeData.fromPalette(CivicThemeData.defaultPalette, brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
