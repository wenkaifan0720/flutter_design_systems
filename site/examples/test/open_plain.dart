import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassSettings;
import 'package:stint_core/stint_core.dart';

/// Stint in [look], for a check that never looks at a picture: Liquid Glass has
/// plain panes, as in its own tests. Glass takes a picture of the page for every
/// frame, which is two thirds of such a check's time.
Future<Widget?> openPlain(String look, StintLaunch launch) async {
  final app = await studies.openStudy(look, launch);
  if (app == null || look != 'liquid_glass') return app;
  return GlassSettings(glass: false, child: app);
}
