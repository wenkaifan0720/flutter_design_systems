// Plain, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark(effects: PixelEffects.plain)
    : PixelThemeData.light(effects: PixelEffects.plain);

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
