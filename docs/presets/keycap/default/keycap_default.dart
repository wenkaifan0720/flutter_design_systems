// Keycap as it ships.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    KeycapThemeData.of(brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
