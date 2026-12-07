// A part's own corners: the step each corner of a part takes, from its style's `corners`, drawn on the theme's corner
// scale as given. A style's `shape` wins, as given; with no override a part keeps its own outline,
// the very border it drew before.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'style_guard.dart';

/// The outline Comic draws at [step] of its scale for [t]: capsule for the extra small step, then small, medium and
/// large.
OutlinedBorder comicOwnShape(ComicThemeData t, RawCorner step) =>
    switch (step) {
      RawCorner.extraSmall => t.shapes.capsule,
      RawCorner.small => t.shapes.small,
      RawCorner.medium => t.shapes.medium,
      RawCorner.large => t.shapes.large,
      RawCorner.full => t.shapes.full,
      RawCorner.none || RawCorner.extraLarge => const RoundedRectangleBorder(),
    };

/// The outline a part whose own corners stand at [step] draws for [look]: [look]'s shape as given; else its corners
/// over the part's own, drawn on [t]'s corner scale as given, start and end mirrored right to left; else [own], or
/// Comic's outline at [step].
OutlinedBorder comicPartShape(
  ComicThemeData t,
  RawStyleOf look,
  RawCorner step, {
  OutlinedBorder? own,
}) {
  final given = look.shape;
  if (given != null) return given;
  final fallback = own ?? comicOwnShape(t, step);
  final radius = look.borderRadius;
  if (radius != null) return comicRadiusShape(fallback, radius);
  final asked = look.corners;
  if (asked == null || asked.isEmpty) return fallback;
  final mine = RawCorners.all(step);
  final held = asked.over(mine);
  if (held == mine) return fallback;
  final scale = t.shapeScheme.corners;
  if (scale.style != RawCornerStyle.round ||
      [
        held.topStart,
        held.topEnd,
        held.bottomStart,
        held.bottomEnd,
      ].contains(RawCorner.full)) {
    return scale.borderOf(held);
  }
  Radius at(RawCorner? corner) {
    final r = scale.radius(corner ?? step);
    return r <= 0 || !r.isFinite ? Radius.zero : Radius.circular(r);
  }

  return RoundedRectangleBorder(
    borderRadius: BorderRadiusDirectional.only(
      topStart: at(held.topStart),
      topEnd: at(held.topEnd),
      bottomStart: at(held.bottomStart),
      bottomEnd: at(held.bottomEnd),
    ),
  );
}

/// [own] with [radius] on its corners, in its own corner style: a style's `borderRadius` on a part's outline.
OutlinedBorder comicRadiusShape(
  OutlinedBorder own,
  BorderRadiusGeometry radius,
) => switch (own) {
  RoundedRectangleBorder() => own.copyWith(borderRadius: radius),
  _ =>
    (RawCornerBorder.maybeFrom(own) ?? RawCornerBorder(side: own.side))
        .copyWith(borderRadius: radius, full: false),
};

/// [look]'s outline over [own]: its shape as given, else [own] with its `borderRadius`, else, given a theme [t], its
/// `corners` over [own]'s, which stands at [step] of [t]'s scale ([comicPartShape]), else [own].
OutlinedBorder comicShapeOr(
  RawStyleOf look,
  OutlinedBorder own, [
  ComicThemeData? t,
  RawCorner step = RawCorner.none,
]) {
  final given = look.shape;
  if (given != null) return given;
  final radius = look.borderRadius;
  if (radius != null) return comicRadiusShape(own, radius);
  final corners = look.corners;
  return t == null || corners == null || corners.isEmpty
      ? own
      : comicPartShape(t, look, step, own: own);
}

/// [shape] with its start and end corners placed for [direction], the page's: for a part drawn in a box that reads
/// in another direction (a code's boxes read left to right in any app), so its corners mirror with the page's parts.
OutlinedBorder comicPlacedShape(
  OutlinedBorder shape,
  TextDirection direction,
) =>
    shape is RoundedRectangleBorder &&
        shape.borderRadius is BorderRadiusDirectional
    ? shape.copyWith(borderRadius: shape.borderRadius.resolve(direction))
    : shape;

/// [comicPartShape] at each state, as a press reads its outline for its ring and tint.
WidgetStateProperty<OutlinedBorder?> comicPartShapes(
  ComicThemeData t,
  RawStyleOf look,
  RawCorner step,
) => WidgetStateProperty.resolveWith(
  (states) => comicPartShape(t, look.at(states), step),
);

/// A bar's decoration: Comic's own [own] (a rule along one edge) unless [look] gives an outline, then that outline
/// filled as [own] is, its border [look]'s side where it gives one; [look]'s `shadows` under either.
Decoration comicBarDecoration(
  RawStyleOf look,
  ComicThemeData t,
  BoxDecoration own,
) {
  if (!comicGivesOutline(look)) {
    return look.shadows == null ? own : own.copyWith(boxShadow: look.shadows);
  }
  final shape = comicShapeOr(look, const RoundedRectangleBorder(), t);
  return ShapeDecoration(
    color: own.color,
    shape: look.side == null ? shape : shape.copyWith(side: look.side),
    shadows: look.shadows,
  );
}
