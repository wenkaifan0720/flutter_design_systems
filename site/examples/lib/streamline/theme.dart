import 'package:streamline_ui/streamline_ui.dart';
import 'package:stint_streamline/design/theme.dart';
export 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return StreamlineApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
