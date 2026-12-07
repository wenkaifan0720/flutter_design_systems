import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:stint_fluent2_design/design/theme.dart';
export 'package:fluent2_design_ui/fluent2_design_ui.dart' show fluent2LoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return Fluent2App(
    light: theme,
    dark: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
