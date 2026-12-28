// Chunky, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) =>
    chunkyStyle(pixelColors(brightness));

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own colours.
PixelColors pixelColors(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark().colors
    : PixelThemeData.light().colors;

/// Chunky: a pixel of 3 in place of 2, and the whole look on that grid.
PixelThemeData chunkyStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, pixelSize: 3);
