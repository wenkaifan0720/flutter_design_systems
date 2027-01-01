// What dart fix makes of GlassSizes, which is GlassDeviceScope since 1.7.0. isDesktopOf is left to the analyzer.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Widget shop() => const GlassSizes.touch(child: GlassApp(home: Text('Shop')));

Widget preview(Key key, Widget child) =>
    GlassSizes.desktop(key: key, child: child);

Widget both(Widget child, {required bool desk}) =>
    desk ? GlassSizes.desktop(child: child) : GlassSizes.touch(child: child);

double edge(BuildContext context) => GlassSizes.isDesktopOf(context) ? 12 : 18;
