// A part's corners on ui_core's per-part override: its own step on all four,
// or the step its style's `corners` names, held to Lacquer's limits
// (`cornerFreedom: uniform`, the steps none to medium) and drawn in the
// theme's corner scale, so they mirror in RTL and follow the theme.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/painting.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The corners a part whose own step is [step] draws: [corners] (its
/// style's) over it, as far as Lacquer allows.
RawCorners lacquerCorners(RawCorner step, RawCorners? corners) =>
    LacquerThemeData.shapeLimits.clampCorners(
      corners,
      base: RawCorners.all(step),
      look: 'Lacquer',
    );

/// A part's outline at [step] on [theme]'s scheme, [corners] its style's.
///
/// A style's [shape] is held to Lacquer's law as its corners are: one
/// radius on all four, from none to medium's. A rounded rectangle within
/// that keeps its radius; a larger one is brought down to medium's; a pill,
/// a circle or corners that differ draw the part's own outline. The shape's
/// side is kept.
RawCornerBorder lacquerShape(
  LacquerThemeData theme,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  RawCorners? corners,
  OutlinedBorder? shape,
}) {
  final own = theme.shapeScheme.corners.borderOf(
    lacquerCorners(step, corners),
    side: side,
  );
  if (shape == null) return own;
  final given = switch (shape) {
    RawCornerBorder(:final borderRadius) ||
    RoundedRectangleBorder(
      :final borderRadius,
    ) => borderRadius.resolve(TextDirection.ltr),
    _ => null,
  };
  final r = given?.topLeft;
  final even =
      given != null &&
      r!.x == r.y &&
      given.topRight == r &&
      given.bottomLeft == r &&
      given.bottomRight == r;
  if (!even) {
    assert(() {
      if (_toldShape.add(shape.runtimeType)) {
        debugPrint(
          'Lacquer draws one radius on all four corners: a style\'s '
          '${shape.runtimeType} draws the part\'s own outline instead.',
        );
      }
      return true;
    }());
    return own.copyWith(side: shape.side);
  }
  final most = theme.shapeScheme.corners.radius(RawCorner.medium);
  return own.copyWith(
    borderRadius: BorderRadius.circular(math.min(r.x, most)),
    side: shape.side,
  );
}

final Set<Type> _toldShape = {};

/// A large part's Deco cut at [step] on [theme]'s scheme: the step's radius
/// is the cut's size. The cut is the part's own drawing, fixed per part, so
/// it reads no style's corners.
double lacquerCut(LacquerThemeData theme, RawCorner step) =>
    theme.shapeScheme.corners.radius(step);
