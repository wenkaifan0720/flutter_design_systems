import 'package:flutter/widgets.dart';

/// Marks [child] as one face for `package:ui_core_test`'s checks: a face whose
/// pixels don't show its edge (a Chisel face on the window's grey, a well, a
/// tab over the panel's rule, a row's check box). A test hands the type to a
/// check (`DesignLabelCheck(faces: {RetroDesktopFaceBounds})`), which then
/// takes its box as the face, whatever it paints. It draws [child] alone.
class RetroDesktopFaceBounds extends StatelessWidget {
  /// Marks [child] as one face.
  const RetroDesktopFaceBounds({super.key, required this.child});

  /// The face.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
