// Studio as it ships.
// Add the package first: flutter pub add studio_ui
import 'package:studio_ui/studio_ui.dart';

StudioThemeData themeFor(Brightness brightness) =>
    StudioThemeData.anodised(brightness);

void main() => runApp(
  StudioApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
