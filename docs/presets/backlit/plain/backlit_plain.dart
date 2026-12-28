// Plain, a preset of Backlit.
// Add the package first: flutter pub add backlit_ui
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(effects: BacklitEffects.plain),
    darkTheme: BacklitThemeData.dark(effects: BacklitEffects.plain),
    home: const Center(child: Text('Hello')),
  ),
);
