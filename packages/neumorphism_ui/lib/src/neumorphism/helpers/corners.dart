// An app's per-part corners: a style's `borderRadius` or `corners` over a part's own outline, each corner drawn as
// given at the theme's scale. A style's `shape` wins over both, and `borderRadius` over `corners`.
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../shapes.dart';
import '../theme.dart';

/// A style layer that keeps a part's own corners whatever its style and its theme give: set over an object's style,
/// whose geometry is the part (a switch's slot, a slider's track).
const NeumorphicStyle neumorphicOwnCorners = NeumorphicStyle(
  corners: WidgetStatePropertyAll(RawCorners()),
);

/// The outline a part draws: [look]'s shape when it gives one; else [own], the part's own, with the radii or the
/// corners [look] gives (see [neumorphicCornered]).
OutlinedBorder neumorphicCut(
  BuildContext context,
  RawStyleOf look,
  OutlinedBorder own,
) =>
    look.shape ??
    neumorphicRadii(own, look.borderRadius) ??
    neumorphicCornered(context, own, look.corners);

/// [own] with each corner at [radii]: a rounded outline whose corners are the radii given, square ones too. Null when
/// no radii are given.
OutlinedBorder? neumorphicRadii(
  OutlinedBorder own,
  BorderRadiusGeometry? radii,
) => radii == null
    ? null
    : switch (own) {
        NeumorphicCellBorder() => own,
        _ => NeumorphicRoundedBorder(side: own.side, borderRadius: radii),
      };

/// [own] with the corners in [corners], each corner at its own step of the theme's scale; a corner left null keeps the
/// part's own. One step on every corner keeps one radius (a piece of a part, a menu's row, takes the part's step all
/// round and stays concentric with it); corners that differ are drawn each its own, and a square corner is square. A
/// circle keeps its round, and a bank's cell follows its bank; a style's `shape` changes either.
OutlinedBorder neumorphicCornered(
  BuildContext context,
  OutlinedBorder own,
  RawCorners? corners,
) {
  if (corners == null || corners.isEmpty) return own;
  final t = NeumorphicTheme.of(context);
  final scale = t.shapeScheme.corners;
  final RawCorner step;
  final double at;
  switch (own) {
    case NeumorphicRoundedBorder(:final radius, borderRadius: null):
      step = _stepOf(t.shapes, radius);
      at = radius;
    case NeumorphicStadiumBorder(:final maxRadius):
      step = RawCorner.full;
      at = maxRadius;
    default:
      // A circle is the part (a round key, a switch's knob): no corners to step. A bank's cell follows its bank.
      return own;
  }
  final all = corners.over(RawCorners.all(step));
  if (all.isUniform) {
    // The part's own step keeps the part's own radius (a chip's, a well's), so only a step given moves it.
    final k = all.topStart!;
    if (k == step) return own;
    if (k == RawCorner.full) {
      return NeumorphicStadiumBorder(
        side: own.side,
        maxRadius: scale.fullMaxRadius ?? at,
      );
    }
    return NeumorphicRoundedBorder(side: own.side, radius: scale.radius(k));
  }
  Radius r(RawCorner k) => Radius.circular(
    k == step
        ? at
        : k == RawCorner.full
        ? scale.fullMaxRadius ?? double.infinity
        : scale.radius(k),
  );
  return NeumorphicRoundedBorder(
    side: own.side,
    borderRadius: BorderRadiusDirectional.only(
      topStart: r(all.topStart!),
      topEnd: r(all.topEnd!),
      bottomStart: r(all.bottomStart!),
      bottomEnd: r(all.bottomEnd!),
    ),
  );
}

// The step a part's own [radius] stands at: the scale's step it equals (a chip's and a well's move with the control's),
// else the nearest.
RawCorner _stepOf(NeumorphicShapes s, double radius) {
  final steps = <(double, RawCorner)>[
    (s.control, RawCorner.medium),
    (s.chip, RawCorner.medium),
    (s.well, RawCorner.medium),
    (s.cap, RawCorner.small),
    (s.slab, RawCorner.large),
    (s.least, RawCorner.extraSmall),
  ];
  for (final (r, step) in steps) {
    if (r == radius) return step;
  }
  var best = steps.first;
  for (final x in steps) {
    if ((x.$1 - radius).abs() < (best.$1 - radius).abs()) best = x;
  }
  return best.$2;
}
