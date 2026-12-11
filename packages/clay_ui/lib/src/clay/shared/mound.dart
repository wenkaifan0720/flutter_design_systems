import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// The face of a flat part (a row, a tab, a place, a day, a key of a slab)
/// in [states]: bare at rest; under the pointer or the keys its clay comes
/// up as a low mound, as a raised part lifts; a press sinks it into a soft well, as
/// every pressed part. The mound is [color], or clay half way to a well's:
/// white clay alone is lost on a white slab. A part lying in a groove gives
/// the groove's clay as [ground]: by day its well is a shade deeper than
/// that; by night, where a groove is as dark as clay gets, the well's floor
/// catches a little light instead, so its shaded lip shows.
///
/// A theme's line ([ClayThemeData.edge]) runs round it in every state, as
/// round any piece. A part that is bare words at rest (a segment, a tab)
/// gives that line as [edge]: it comes and goes with the clay.
ClaySurfaceDecoration clayMound(
  ClayColors c,
  Set<WidgetState> states, {
  required double radius,
  Color? color,
  Color? ground,
  BorderSide? edge,
  OutlinedBorder? shape,
}) {
  if (states.contains(WidgetState.pressed)) {
    final night = c.brightness == Brightness.dark;
    final well = ClaySurfaceDecoration.well(
      c,
      color: ground == null
          ? null
          : night
          ? Color.lerp(ground, c.risen, 0.32)
          : Color.lerp(ground, c.shadeOf(ground), 0.12),
      radius: radius,
    );
    // By night its lip catches four times the light: the well is as dark
    // as clay gets, so its shade has nothing darker to reach for.
    return well.copyWith(
      shape: shape,
      shadeOpacity: well.shadeOpacity * 1.3,
      lightOpacity: night
          ? math.min(1, well.lightOpacity * 4)
          : well.lightOpacity,
      side: edge,
    );
  }
  final up = ClaySurfaceDecoration.flat(
    c,
    color: color ?? Color.lerp(c.risen, c.well, 0.5),
    radius: radius,
  ).copyWith(shape: shape);
  if (!states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.focused)) {
    // Level with the ground and unseen, so the mound grows out of it.
    return up.copyWith(
      color: up.color.withValues(alpha: 0),
      elevation: 0,
      lightOpacity: 0,
      shadeOpacity: 0,
      shadowOpacity: 0,
      side: edge?.copyWith(color: edge.color.withValues(alpha: 0)),
    );
  }
  // Half a raised part's height: lower, its shadow is too soft to find.
  return up.copyWith(elevation: 0.5, lift: 1, side: edge);
}
