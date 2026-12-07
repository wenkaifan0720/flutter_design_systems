import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/design/theme.dart';
export 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show retroDesktopLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return RetroDesktopApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
