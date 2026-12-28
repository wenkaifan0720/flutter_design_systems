// Brutalism as it ships.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    BrutalThemeData.fromPalette(BrutalThemeData.defaultPalette, brightness);

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
