// Art Deco as it ships.
// Add the package first: flutter pub add lacquer_ui
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) =>
    LacquerThemeData.fromPalette(LacquerThemeData.defaultPalette, brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
