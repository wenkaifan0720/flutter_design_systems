import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_lacquer/design/theme.dart';
export 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;
export 'package:stint_lacquer/fonts.dart' show siteStyleFonts;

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
      return LacquerApp(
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
