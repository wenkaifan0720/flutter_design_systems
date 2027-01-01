import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_one_design/design/theme.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
export 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;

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
      return OneApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        scrollBehavior: const _ScrollBehavior(),
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}

/// The look's scrolling, on the platform in force instead of the reader's
/// device.
class _ScrollBehavior extends OneScrollBehavior {
  const _ScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);
}
