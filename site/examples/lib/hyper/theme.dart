import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_hyper_design/design/theme.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
export 'package:hyper_design_ui/hyper_design_ui.dart' show hyperLoadFonts;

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
      return HyperApp(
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
class _ScrollBehavior extends HyperScrollBehavior {
  const _ScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);
}
