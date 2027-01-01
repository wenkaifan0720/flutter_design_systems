import 'package:gloss_ui/gloss_ui.dart';
import 'package:stint_gloss/design/theme.dart';

import '../preview_platform.dart';

export 'package:gloss_ui/gloss_ui.dart' show glossLoadFonts;
export 'package:stint_gloss/fonts.dart' show siteStyleFonts;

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
      return GlossApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        // The app sets its own scrolling below its builder.
        home: PreviewScrolling(child: home),
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
