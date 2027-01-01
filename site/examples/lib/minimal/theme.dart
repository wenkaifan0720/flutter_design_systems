import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_minimal/design/theme.dart';
export 'package:minimal_ui/minimal_ui.dart' show minimalLoadFonts;
export 'package:stint_minimal/fonts.dart' show siteStyleFonts;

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
      return MinimalApp(
        light: theme,
        dark: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
