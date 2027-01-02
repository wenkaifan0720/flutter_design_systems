// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

import '../grid/grid.dart';

/// Uncovers [child] from the top or from the start, in steps of 2 pixels, as
/// something comes or goes, as a menu does. Nothing fades here.
class Win95Uncovered extends StatelessWidget {
  const Win95Uncovered({
    super.key,
    required this.presence,
    this.axis = Axis.vertical,
    this.fromEnd = false,
    required this.child,
  });

  final Animation<double> presence;
  final Axis axis;

  /// Whether what is left of it is at the end of the line.
  final bool fromEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: _Uncovers(
      presence,
      Win95Grid.of(context),
      axis,
      isLeft: (Directionality.of(context) == TextDirection.ltr) != fromEnd,
    ),
    child: child,
  );
}

class _Uncovers extends CustomClipper<Rect> {
  const _Uncovers(this.presence, this.grid, this.axis, {required this.isLeft})
    : super(reclip: presence);

  final Animation<double> presence;
  final Win95Grid grid;
  final Axis axis;
  final bool isLeft;

  @override
  Rect getClip(Size size) {
    final share = presence.value.clamp(0.0, 1.0);
    if (share == 1) return (Offset.zero & size).inflate(grid.size(4));
    double part(double whole) =>
        grid.size(2 * (grid.round(whole * share) ~/ 2));
    if (axis == Axis.vertical) {
      return Rect.fromLTWH(0, 0, size.width, part(size.height));
    }
    final width = part(size.width);
    return Rect.fromLTWH(
      isLeft ? 0 : size.width - width,
      0,
      width,
      size.height,
    );
  }

  @override
  bool shouldReclip(_Uncovers old) =>
      old.presence != presence ||
      old.grid != grid ||
      old.axis != axis ||
      old.isLeft != isLeft;
}
