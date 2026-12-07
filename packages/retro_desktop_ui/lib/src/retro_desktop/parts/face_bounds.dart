import 'package:flutter/widgets.dart';

/// Marks [child] as one surface for `package:ui_core_test`'s checks: a surface whose
/// pixels don't show its edge (a Chisel surface on the window's grey, a well, a
/// tab over the panel's rule, a row's check box). A test hands the type to a
/// check (`DesignLabelCheck(faces: {RetroDesktopFaceBounds})`), which then
/// takes its box as the surface, whatever it paints. It draws [child] alone.
class RetroDesktopFaceBounds extends StatelessWidget {
  /// Marks [child] as one surface.
  const RetroDesktopFaceBounds({super.key, required this.child});

  /// The surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
