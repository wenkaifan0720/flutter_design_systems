// Frosted Glass as it ships.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    FrostedThemeData.opal(brightness);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
