// Cyberpunk as it ships.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    CyberdeckThemeData.fromPalette(
      CyberdeckThemeData.defaultPalette,
      brightness,
    );

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
