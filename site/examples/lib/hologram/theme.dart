import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/design/theme.dart';
export 'package:stint_hologram/fonts.dart' show siteStyleFonts;
export 'package:stint_hologram/stint_hologram.dart' show loadHologramSite;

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
      return HologramApp(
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
