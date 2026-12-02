import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:stint_cyberdeck/design/theme.dart';
export 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return CyberdeckApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
