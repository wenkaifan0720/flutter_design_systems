import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// The face of a flat part (a row, a tab, a place, a day, a key of a slab)
/// in [states]: bare at rest; under the pointer its clay comes up as a low
/// mound, as a raised part lifts; a press sinks the mound into a dent, as
/// every pressed part. The mound is [color], or clay half way to a well's:
/// white clay alone is lost on a white slab.
ClaySurfaceDecoration clayMound(
  ClayColors c,
  Set<WidgetState> states, {
  required double radius,
  Color? color,
  OutlinedBorder? shape,
}) {
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  final up = ClaySurfaceDecoration.flat(
    c,
    color: color ?? Color.lerp(c.risen, c.well, 0.5),
    radius: radius,
  ).copyWith(shape: shape);
  if (!pressed && !hovered) {
    // Level with the ground and unseen, so the mound grows out of it.
    return up.copyWith(
      color: up.color.withValues(alpha: 0),
      elevation: 0,
      lightOpacity: 0,
      shadeOpacity: 0,
      shadowOpacity: 0,
    );
  }
  // Half a raised part's height: lower, its shadow is too soft to find.
  return up.copyWith(
    elevation: 0.5,
    press: pressed ? 1 : 0,
    lift: pressed ? 0 : 1,
  );
}
