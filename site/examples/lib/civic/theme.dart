import 'package:civic_ui/civic_ui.dart';
import 'package:stint_civic/design/theme.dart';
export 'package:civic_ui/civic_ui.dart' show civicLoadFonts;
export 'package:stint_civic/fonts.dart' show siteStyleFonts;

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
      return CivicApp(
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
