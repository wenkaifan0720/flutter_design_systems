import 'package:cupertino_ui/cupertino_ui.dart';

/// Cupertino draws with the platform's text face and the preloaded
/// CupertinoIcons font.
Future<void> cupertinoLoadFonts() async {}

/// Flutter's Cupertino library as a Flutter developer starts with it: a
/// [CupertinoApp] by day or by night. It has no style presets or palettes of
/// ours, so [preset] and [palette] change nothing.
Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) => CupertinoApp(
  theme: CupertinoThemeData(brightness: brightness),
  navigatorKey: navigator,
  debugShowCheckedModeBanner: false,
  builder: (context, child) => builder(
    context,
    DefaultTextStyle(
      style: CupertinoTheme.of(context).textTheme.textStyle,
      child: child!,
    ),
  ),
  // The page's ground, painted within the route as CupertinoPageScaffold
  // paints it: the route's own layer sits over anything drawn around the
  // navigator.
  home: Builder(
    builder: (context) => ColoredBox(
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: home,
    ),
  ),
);
