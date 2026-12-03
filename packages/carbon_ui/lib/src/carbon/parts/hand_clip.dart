// A child cut to a box inside its own (so a tint inside a framed part never
// runs over the frame).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] cut to its box less [inset], its corners [radii]: what [child]
/// paints is cut, never where it is tapped (a tap anywhere in the box
/// reaches [child], as a screen reader outlines it).
class CarbonClip extends StatelessWidget {
  /// Cuts [child] to its box less [inset].
  const CarbonClip({
    super.key,
    this.radii = BorderRadius.zero,
    this.inset = 0,
    required this.child,
  });

  /// Its corners.
  final BorderRadiusGeometry radii;

  /// How far inside the box the cut runs; [child] still fills the box.
  final double inset;

  /// What is cut.
  final Widget child;

  @override
  Widget build(BuildContext context) => _ClipPath(
    clipper: _Clipper(radii.resolve(Directionality.of(context)), inset),
    child: child,
  );
}

class _ClipPath extends SingleChildRenderObjectWidget {
  const _ClipPath({required this.clipper, super.child});

  final _Clipper clipper;

  @override
  RenderClipPath createRenderObject(BuildContext context) =>
      _RenderClip(clipper: clipper);

  @override
  void updateRenderObject(BuildContext context, RenderClipPath renderObject) {
    renderObject.clipper = clipper;
  }
}

class _RenderClip extends RenderClipPath {
  _RenderClip({super.clipper});

  // Taps reach the whole box, not only the cut.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    return hitTestChildren(result, position: position) || hitTestSelf(position);
  }
}

class _Clipper extends CustomClipper<Path> {
  const _Clipper(this.radii, this.inset);

  final BorderRadius radii;
  final double inset;

  @override
  Path getClip(Size size) {
    final rect = (Offset.zero & size).deflate(inset);
    return Path()..addRRect(radii.toRRect(rect));
  }

  @override
  bool shouldReclip(_Clipper old) => old.radii != radii || old.inset != inset;
}
