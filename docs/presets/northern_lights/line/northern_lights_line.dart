// Line, a preset of Northern Lights.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(effects: AuroraEffects.line),
    darkTheme: AuroraThemeData.dark(effects: AuroraEffects.line),
    home: const Center(child: Text('Hello')),
  ),
);
