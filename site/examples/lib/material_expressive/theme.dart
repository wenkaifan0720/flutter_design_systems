import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_material_expressive/design/theme.dart';
export 'package:material_expressive_ui/material_expressive_ui.dart'
    show expressiveLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return ExpressiveApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
