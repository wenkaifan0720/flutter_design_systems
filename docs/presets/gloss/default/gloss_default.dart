// Gloss as it ships.
// Add the package first: flutter pub add gloss_ui
import 'package:gloss_ui/gloss_ui.dart';

GlossThemeData themeFor(Brightness brightness) =>
    GlossThemeData.jade(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
