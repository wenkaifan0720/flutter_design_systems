/// A radius between Clay's corner steps, the radius a part draws, and the
/// corner of the slab a row stands on.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// Scales a corner that sits between Clay's steps with the theme's control
/// step. [radius] is the corner at Clay's own control step (16); the result
/// keeps its proportion as an app's theme makes the steps rounder or
/// squarer: a link's focus well, a key cap, a table's rows and cells.
double clayCornerBetween(ClayThemeData theme, double radius) =>
    radius * theme.shapeScheme.corners.medium / 16;

/// The corner radius a part draws whose own corners are the step [base] (or
/// [own], a radius between the steps): a style's `shape` as given, as
/// Material's `ButtonStyle.shape` is; else a style's `corners` when they
/// are one step on every corner (a face takes one radius, so corners that
/// differ leave the part its own); else its own. A step is the theme's, so
/// it follows a rounder or a squarer scheme and its lerps.
double clayCornerRadius(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final scale = theme.shapeScheme.corners;
  final mine = own ?? scale.radius(base);
  final shape = layered.shape;
  if (shape != null) return clayRadiusOf(shape, mine);
  final corners = layered.corners;
  if (corners == null) return mine;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length != 1) return mine;
  final step = steps.single;
  return step == null || step == base ? mine : scale.radius(step);
}

/// The outline a part draws whose own corners are the step [base] (or
/// [own]), when one radius can't draw it: a style's `shape` that is not a
/// stadium or one continuous corner (a circular corner, a bevel, corners
/// that differ) as given; a style's `corners` that differ corner to corner
/// as a continuous corner of each step. Null: Clay's own corner of
/// [clayCornerRadius].
OutlinedBorder? clayCornerShape(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final shape = layered.shape;
  if (shape != null) return clayOwnCorner(shape) ? null : shape;
  final corners = layered.corners;
  if (corners == null) return null;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length == 1) return null;
  final scale = theme.shapeScheme.corners;
  final mine = own ?? scale.radius(base);
  Radius r(RawCorner? step) =>
      Radius.circular(step == null ? mine : scale.radius(step));
  return RoundedSuperellipseBorder(
    borderRadius: BorderRadiusDirectional.only(
      topStart: r(corners.topStart),
      topEnd: r(corners.topEnd),
      bottomStart: r(corners.bottomStart),
      bottomEnd: r(corners.bottomEnd),
    ),
  );
}

/// Whether Clay's own corner draws [shape]: a stadium, or a rounded
/// superellipse with one round corner all four ways (Clay's own outline).
/// Any other outline is drawn as given.
bool clayOwnCorner(OutlinedBorder shape) => switch (shape) {
  StadiumBorder() => true,
  RoundedSuperellipseBorder(:final borderRadius) => () {
    final r = borderRadius.resolve(TextDirection.ltr);
    return r.topLeft.x == r.topLeft.y &&
        r.topLeft == r.topRight &&
        r.topLeft == r.bottomLeft &&
        r.topLeft == r.bottomRight;
  }(),
  _ => false,
};

/// The line round a part: its style's `side`, else its style's shape's
/// own side when it has one; null leaves the theme's ([ClayThemeData.edge]).
BorderSide? claySideOf(RawStyleOf layered) {
  final side = layered.side;
  if (side != null) return side;
  final own = layered.shape?.side;
  return own == null || own.style == BorderStyle.none ? null : own;
}

/// [face] with the outline, the line, the depth and the shadows a part's
/// style gives it ([clayCornerShape], [claySideOf], [clayAtDepth], and its
/// `shadows` in place of the clay's own).
ClayFace clayStyledFace(
  ClayFace face,
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final shape = clayCornerShape(theme, layered, base, own: own);
  final side = claySideOf(layered);
  final depth = layered.depth;
  final shadows = layered.shadows;
  if (shape == null && side == null && depth == null && shadows == null) {
    return face;
  }
  final styled = face.copyWith(shape: shape, side: side, shadows: shadows);
  return depth == null ? styled : clayAtDepth(styled, depth);
}

/// [face] standing [depth] times as far from the ground as Clay draws it,
/// its light, shade and shadow as much stronger or fainter: 0 lies flat on
/// the ground with none, 1 is as drawn, 2 stands twice as high; below 0 it
/// is pressed into the ground, a well.
///
/// ```dart
/// clayAtDepth(ClayFace.raised(ClayTheme.of(context).colors), 0.5)
/// ```
ClayFace clayAtDepth(ClayFace face, double depth) {
  final k = depth.abs();
  return face.copyWith(
    elevation: face.elevation * depth,
    lightOpacity: face.lightOpacity * k,
    shadeOpacity: face.shadeOpacity * k,
    shadowOpacity: face.shadowOpacity * k,
  );
}

/// The cursor a part's style layers ask for, state by state: null when no
/// layer sets one, so the part keeps its own (a hand over what presses).
MouseCursor? clayCursor(List<RawStyle?> layers) {
  if (layers.every((s) => s?.mouseCursor == null)) return null;
  return WidgetStateMouseCursor.resolveWith(
    (states) =>
        RawStyleOf(layers, states).mouseCursor ??
        (states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click),
  );
}

/// A part's box from its style: at least [minimum] (the part's own floor,
/// or the style's `minimumSize`), at most the style's `maximumSize`, and
/// its `fixedSize` on each axis that size gives, as `ButtonStyle` sizes a
/// button.
BoxConstraints clayBox(RawStyleOf layered, Size minimum) {
  final most = layered.maximumSize ?? Size.infinite;
  var box = BoxConstraints(
    minWidth: minimum.width,
    minHeight: minimum.height,
    maxWidth: math.max(minimum.width, most.width),
    maxHeight: math.max(minimum.height, most.height),
  );
  final fixed = layered.fixedSize;
  if (fixed != null) {
    final size = box.constrain(fixed);
    if (fixed.width.isFinite) {
      box = box.copyWith(minWidth: size.width, maxWidth: size.width);
    }
    if (fixed.height.isFinite) {
      box = box.copyWith(minHeight: size.height, maxHeight: size.height);
    }
  }
  return box;
}

/// The corner radius of the slab a row stands on (a [ClayGroup]'s), so what
/// a row draws inside it (its plate, an open swipe row's actions) keeps
/// concentric with it whatever corners the group's style gives it.
class ClaySlabCorner extends InheritedWidget {
  /// Gives [child] the slab's corner [radius].
  const ClaySlabCorner({super.key, required this.radius, required super.child});

  /// The slab's corner radius.
  final double radius;

  /// The corner of the slab round [context], or null off a slab.
  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>()?.radius;

  @override
  bool updateShouldNotify(ClaySlabCorner old) => old.radius != radius;
}
