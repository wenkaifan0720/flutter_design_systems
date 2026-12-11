import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/design/theme.dart';
export 'package:pixel_art_ui/pixel_art_ui.dart' show pixelLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return PixelApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
