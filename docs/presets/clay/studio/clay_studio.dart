// Studio lavender, a preset of Claymorphism.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    studioStyle(studioColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Studio lavender: light falling straight from the top, a lighter shadow,
/// wider filled keys with tracked words.
ClayThemeData studioStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  light: ClayLight.top,
  relief: const ClayRelief(shadow: 0.85),
  filledButtonStyle: const ClayStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
  buttonStyle: const ClayStyle(
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
);

/// Studio lavender's colours: a lavender key on Clay's own ground.
ClayColors studioColors(Brightness brightness) => ClayThemeData.from(
  accent: const Color(0xFF8E7CF0),
  brightness: brightness,
).colors;
