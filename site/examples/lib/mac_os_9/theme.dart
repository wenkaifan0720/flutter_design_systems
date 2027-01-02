import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_mac_os_9/design/theme.dart';
export 'package:mac_os_9_ui/mac_os_9_ui.dart' show macOs9LoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  return Builder(
    builder: (context) {
      final theme = siteThemeOn(context, preset, palette, brightness);
      return MacOs9App(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
