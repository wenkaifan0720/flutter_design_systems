import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_liquid_glass_design/design/theme.dart';
export 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show loadGlass;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  return GlassApp(
    brightness: brightness,
    accent: siteAccent(palette),
    style: siteGlassStyle(preset),
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
