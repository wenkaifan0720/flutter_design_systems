import 'package:material_ui/material_ui.dart';

/// Material draws with Roboto and its icon font, both preloaded by the site.
Future<void> materialLoadFonts() async {}

/// Flutter's Material library as a Flutter developer starts with it: a
/// [MaterialApp] by day or by night. It has no style presets or palettes of
/// ours, so [preset] and [palette] change nothing.
Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = ThemeData(brightness: brightness);
  return MaterialApp(
    theme: theme,
    navigatorKey: navigator,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => builder(
      context,
      Material(color: theme.colorScheme.surface, child: child),
    ),
    home: home,
  );
}
