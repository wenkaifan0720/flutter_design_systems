import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [child] as it appears, such as a menu.
Widget expressiveEntering(
  Animation<double> presence,
  Widget child, {
  bool above = false,
}) => AnimatedBuilder(
  animation: presence,
  child: child,
  builder: (context, child) {
    final value = presence.value.clamp(0.0, 1.0);
    return Opacity(
      opacity: value,
      child: Transform.scale(
        scale: 0.92 + 0.08 * value,
        alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
        child: child,
      ),
    );
  },
);

/// The point of [menu] from which it grows out of [anchor], from its corner.
Offset expressiveMenuOrigin(Rect anchor, Rect menu) => Offset(
  _pivot(anchor.left, anchor.right, menu.left, menu.right) * menu.width,
  _pivot(anchor.top, anchor.bottom, menu.top, menu.bottom) * menu.height,
);

// Where that is along one side, from 0 to 1.
double _pivot(
  double anchorStart,
  double anchorEnd,
  double menuStart,
  double menuEnd,
) {
  if (menuStart >= anchorEnd) return 0;
  if (menuEnd <= anchorStart) return 1;
  final extent = menuEnd - menuStart;
  if (extent == 0) return 0;
  final middle =
      (math.max(anchorStart, menuStart) + math.min(anchorEnd, menuEnd)) / 2;
  return (middle - menuStart) / extent;
}
