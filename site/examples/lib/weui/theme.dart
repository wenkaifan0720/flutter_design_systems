import 'package:stint_we_design/design/theme.dart';
import 'package:we_design_ui/we_design_ui.dart';
export 'package:stint_we_design/fonts.dart' show loadWeDesignSiteFonts;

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
      return WeApp(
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
