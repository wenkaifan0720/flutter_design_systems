/// A part's corner on Gloss's steps.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The corner of [step] in [theme]; with [at], a part's corner at Gloss's own
/// [step], kept in proportion as an app's theme makes the step rounder or
/// squarer: a table's tick (6 beside a socket's 7), a row's plate in its
/// well (10 in a well of 16).
double glossCorner(GlossThemeData theme, RawCorner step, [double? at]) {
  final r = theme.shapeScheme.corners.radius(step);
  if (at == null) return r;
  return r * at / GlossThemeData.defaultShapeScheme.corners.radius(step);
}

/// A corner of a surface's [GlossSurfaceDecoration.corners] that reaches half the surface's
/// shorter side, as the surface is laid out: a [RawCorner.full] step.
const double glossFullCorner = 1e6;

/// The corners [layered] gives a part whose own corners are [own], in a
/// surface's own frame (start on the left: a surface's painter turns right to
/// left), or null when it gives none and the part keeps its own.
///
/// Shape, explicit radius, then corner steps determine the round outline.
BorderRadius? glossCornersOf(
  GlossThemeData theme,
  RawStyleOf layered,
  RawCorner own,
  TextDirection direction,
) {
  final chosen = glossShapeStyle(layered);
  final shape = chosen.shape;
  if (shape != null) return _radiiOf(shape, direction);
  final radius = chosen.borderRadius;
  if (radius != null) {
    return _radiiOf(RoundedRectangleBorder(borderRadius: radius), direction);
  }
  final override = chosen.corners;
  if (override == null) return null;
  final held = override.over(RawCorners.all(own));
  final scale = theme.shapeScheme.corners;
  Radius at(RawCorner? step) => switch (step ?? RawCorner.none) {
    RawCorner.none => Radius.zero,
    RawCorner.full => const Radius.circular(glossFullCorner),
    final s => Radius.circular(scale.radius(s)),
  };
  return BorderRadius.only(
    topLeft: at(held.topStart),
    topRight: at(held.topEnd),
    bottomLeft: at(held.bottomStart),
    bottomRight: at(held.bottomEnd),
  );
}

/// [radii] drawn [by] further in, each corner concentric with its own (a
/// square one stays square): a plate inside a part whose corners an app
/// gave, or null when it gave none.
BorderRadius? glossCornersInset(BorderRadius? radii, double by) {
  if (radii == null) return null;
  Radius less(Radius r) => r == Radius.zero
      ? r
      : Radius.elliptical(
          r.x >= glossFullCorner ? r.x : (r.x - by).clamp(0, double.infinity),
          r.y >= glossFullCorner ? r.y : (r.y - by).clamp(0, double.infinity),
        );
  return BorderRadius.only(
    topLeft: less(radii.topLeft),
    topRight: less(radii.topRight),
    bottomLeft: less(radii.bottomLeft),
    bottomRight: less(radii.bottomRight),
  );
}

/// A key's corners in a row of keys whose outer corners are [outer] (a
/// surface's own frame): its start corners [outer]'s when it [starts] the row,
/// its end corners when it [ends] it, the rest [own], so the joins between
/// keys stay as Gloss draws them.
BorderRadius glossEndCorners(
  BorderRadius outer,
  Radius own, {
  required bool starts,
  required bool ends,
}) => BorderRadius.only(
  topLeft: starts ? outer.topLeft : own,
  bottomLeft: starts ? outer.bottomLeft : own,
  topRight: ends ? outer.topRight : own,
  bottomRight: ends ? outer.bottomRight : own,
);

// [shape]'s corners in a face's own frame, start on the left, or null for a
// border Gloss doesn't draw. A physical radius (left, right) keeps its side:
// right to left it is turned back, since the painter turns the face.
BorderRadius? _radiiOf(ShapeBorder shape, TextDirection direction) {
  const full = BorderRadius.all(Radius.circular(glossFullCorner));
  final BorderRadiusGeometry? radii = switch (shape) {
    StadiumBorder() || CircleBorder() => full,
    RawCornerBorder(full: true) => full,
    RawCornerBorder(:final borderRadius) => borderRadius,
    RoundedRectangleBorder(:final borderRadius) => borderRadius,
    _ => null,
  };
  if (radii == null) return null;
  if (radii is BorderRadius) {
    if (direction == TextDirection.ltr) return radii;
    return BorderRadius.only(
      topLeft: radii.topRight,
      topRight: radii.topLeft,
      bottomLeft: radii.bottomRight,
      bottomRight: radii.bottomLeft,
    );
  }
  return radii.resolve(TextDirection.ltr);
}

/// A fill's corners in a groove whose inside corners are [inner] (a surface's
/// own frame, start on the left), the fill [height] tall and [gap] short of
/// the groove's end: its start corners the groove's; its tip round by its
/// height while it stands short of the end, easing into the groove's end
/// corners over the last [height] of the run, so a fill takes an app's end
/// corners only where it meets them. Null (the part's own corners) stays
/// null.
BorderRadius? glossFillCorners(BorderRadius? inner, double height, double gap) {
  if (inner == null) return null;
  final half = height / 2;
  final own = Radius.circular(half);
  final reach = (1 - gap / math.max(1.0, height)).clamp(0.0, 1.0);
  Radius tip(Radius r) =>
      Radius.lerp(own, Radius.circular(math.min(r.x, half)), reach)!;
  return inner.copyWith(
    topRight: tip(inner.topRight),
    bottomRight: tip(inner.bottomRight),
  );
}

/// [rect] with [corners], none past half the shorter side (a full corner
/// reaches it), as a surface is drawn with them.
RRect glossCornersOutline(Rect rect, BorderRadius corners) {
  final most = rect.shortestSide / 2;
  Radius held(Radius r) => Radius.elliptical(
    r.x.clamp(0, most).toDouble(),
    r.y.clamp(0, most).toDouble(),
  );
  return RRect.fromRectAndCorners(
    rect,
    topLeft: held(corners.topLeft),
    topRight: held(corners.topRight),
    bottomLeft: held(corners.bottomLeft),
    bottomRight: held(corners.bottomRight),
  );
}

/// Clips to [radii] (a surface's own frame, start on the left) as a surface is
/// drawn with them: right to left turned, a full corner half the shorter
/// side. What a part holds (a card's picture) stays inside its corners.
class GlossCornerClipper extends CustomClipper<RRect> {
  /// A clip to [radii], laid in [direction].
  GlossCornerClipper(this.radii, this.direction);

  /// The corners, start on the left.
  final BorderRadius radii;

  /// Which way the part reads: right to left, start is on the right.
  final TextDirection direction;

  @override
  RRect getClip(Size size) {
    final r = direction == TextDirection.ltr
        ? radii
        : BorderRadius.only(
            topLeft: radii.topRight,
            topRight: radii.topLeft,
            bottomLeft: radii.bottomRight,
            bottomRight: radii.bottomLeft,
          );
    return glossCornersOutline(Offset.zero & size, r);
  }

  @override
  bool shouldReclip(GlossCornerClipper oldClipper) =>
      oldClipper.radii != radii || oldClipper.direction != direction;
}

/// The first layer that specifies an outline, including radius shorthands.
RawStyleOf glossShapeStyle(RawStyleOf styles) {
  for (final style in styles.layers) {
    if (style == null) continue;
    final layer = RawStyleOf([style], styles.states);
    if (layer.shape != null ||
        layer.borderRadius != null ||
        layer.corners != null) {
      return layer;
    }
  }
  return const RawStyleOf([], {});
}

/// The part's resolved outline for a free-form painter. Round outlines also
/// expose their radii to the original mould, preserving its light and shadow.
OutlinedBorder? glossMould(RawStyleOf styles, GlossThemeData theme) {
  final shape = glossShapeStyle(styles).shape;
  if (theme.shapeScheme.corners.style != RawCornerStyle.round ||
      (shape != null && shape.side != BorderSide.none)) {
    return shape;
  }
  if (shape is RoundedRectangleBorder ||
      shape is StadiumBorder ||
      shape is CircleBorder) {
    return null;
  }
  return shape;
}

/// Insets the same mould for a seated insert.
OutlinedBorder? glossInsetMould(OutlinedBorder? shape, double inset) =>
    RawCornerBorder.maybeFrom(shape)?.inset(EdgeInsets.all(inset)) ?? shape;

/// Resolved size limits for the visible control. Infinite fixed axes stay flexible.
BoxConstraints glossConstraints(
  RawStyleOf styles, {
  Size minimum = Size.zero,
  Size maximum = Size.infinite,
}) {
  final min = styles.minimumSize ?? minimum;
  final max = styles.maximumSize ?? maximum;
  final limits = BoxConstraints(
    minWidth: math.min(min.width, max.width),
    minHeight: math.min(min.height, max.height),
    maxWidth: max.width,
    maxHeight: max.height,
  );
  final fixed = styles.fixedSize;
  return fixed == null
      ? limits
      : limits.tighten(
          width: fixed.width.isFinite ? fixed.width : null,
          height: fixed.height.isFinite ? fixed.height : null,
        );
}

/// How tall a control [height] tall stands at the reader's text size: every
/// control grows by the body line, so a field, a select and a button side by
/// side stay one height and large text stays clear of their edges.
double glossGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      GlossTheme.of(context).textTheme.body,
    );

/// The painted size for a part that hugs a default size.
Size glossBodySize(RawStyleOf styles, Size own) =>
    glossConstraints(styles).constrain(own);

/// Minimum hit area for a styled part, independently of the painted body.
Size glossHitSize(BuildContext context, RawStyleOf styles) {
  final targets = RawTapTargets.of(context);
  final input = targets.inputOn();
  final floor = targets.sizeFor(input);
  final standard = RawTapTargets.fallback.sizeFor(input);
  final requested = styles.tapTargetSize ?? Size.zero;
  return Size(
    math.max(standard.width, math.max(floor.width, requested.width)),
    math.max(standard.height, math.max(floor.height, requested.height)),
  );
}

/// Carries a group's mould to the inset plates it contains.
class GlossGroupMould extends InheritedWidget {
  /// Provides the outer corners in the painter's reading direction.
  const GlossGroupMould({
    super.key,
    required this.corners,
    required this.shape,
    required super.child,
  });

  /// The group's round corners.
  final BorderRadius corners;

  /// The group's free-form mould.
  final OutlinedBorder? shape;

  /// The closest mould around a row.
  static GlossGroupMould? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlossGroupMould>();

  @override
  bool updateShouldNotify(GlossGroupMould oldWidget) =>
      oldWidget.corners != corners || oldWidget.shape != shape;
}

/// Resolves an invalid part's border: [styles]' own side, as an app gives it
/// for the state. Gloss's parts no longer recolour a side in error (an error
/// is the ruby gel under a well's glaze), so [errorInk] is not read.
@Deprecated(
  'Use the style\'s side; an error no longer recolours it. '
  'This was deprecated in gloss_ui 5.2.0.',
)
BorderSide? glossStateSide(RawStyleOf styles, Color errorInk) => styles.side;
