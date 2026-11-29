// A part's corners on ui_core's per-part override: its own step on all four,
// or the step its style's `corners` names, held to Lacquer's limits
// (`cornerFreedom: uniform`, the steps none to medium) and drawn in the
// theme's corner scale, so they mirror in RTL and follow the theme.
import 'package:flutter/painting.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The corners a part whose own step is [step] draws: [corners] (its
/// style's) over it, as far as Lacquer allows.
RawCorners lacquerCorners(RawCorner step, RawCorners? corners) =>
    LacquerThemeData.shapeLimits.clampCorners(
      corners,
      base: RawCorners.all(step),
      look: 'Lacquer',
    );

/// A part's outline at [step] on [theme]'s scheme, [corners] its style's.
RawCornerBorder lacquerShape(
  LacquerThemeData theme,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  RawCorners? corners,
}) => theme.shapeScheme.corners.borderOf(
  lacquerCorners(step, corners),
  side: side,
);

/// A large part's Deco cut at [step] on [theme]'s scheme: the step's radius
/// is the cut's size. The cut is the part's own drawing, fixed per part, so
/// it reads no style's corners.
double lacquerCut(LacquerThemeData theme, RawCorner step) =>
    theme.shapeScheme.corners.radius(step);
