import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:stint_ant_design/design/theme.dart';
export 'package:stint_ant_design/fonts.dart'
    show loadAntDesignSiteFonts, siteStyleFonts;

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
      return AntApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        // On a card's ground, as Ant Design shows its own examples: lines, tags and
        // empty places are made for it.
        home: Builder(
          builder: (context) => ColoredBox(
            color: AntTheme.of(context).colors.container,
            child: home,
          ),
        ),
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
