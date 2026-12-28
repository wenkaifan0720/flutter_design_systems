// Plain, a preset of Northern Lights.
// Add the package first: flutter pub add northern_lights_ui
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(effects: AuroraEffects.plain),
    darkTheme: AuroraThemeData.dark(effects: AuroraEffects.plain),
    home: const Center(child: Text('Hello')),
  ),
);
