import 'package:flutter/widgets.dart';

/// Marks [child]'s box as one face for `package:ui_core_test`'s label-centring
/// check, as Flutter's own private test hooks do: a face whose pixels don't
/// show its edge (a Chisel surface on the window's grey, a tab over the panel's
/// rule, a row's check box, a tile with no face of its own). A test names the
/// type (`DesignLabelCheck(faces: {RetroDesktopFaceBounds})`) and the check
/// takes its box as the face, whatever it paints. Never exported; it draws
/// [child] alone.
class RetroDesktopFaceBounds extends StatelessWidget {
  /// Marks [child] as one surface.
  const RetroDesktopFaceBounds({super.key, required this.child});

  /// The surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
