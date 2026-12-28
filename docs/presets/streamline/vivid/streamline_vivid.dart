// Vivid, a preset of Streamline.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark(effects: StreamlineEffects.vivid)
    : StreamlineThemeData.light(effects: StreamlineEffects.vivid);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
