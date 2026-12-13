import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/design/theme.dart';
export 'package:polariscope_ui/polariscope_ui.dart' show polariscopeLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return PolariscopeApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
