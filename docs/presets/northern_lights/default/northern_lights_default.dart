// Northern Lights as it ships.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
