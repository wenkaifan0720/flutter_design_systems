import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/design/theme.dart';
export 'package:neumorphism_ui/neumorphism_ui.dart' show neumorphicLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return NeumorphicApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
