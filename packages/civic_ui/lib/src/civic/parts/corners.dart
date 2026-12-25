/// The outline a shaped part of Civic draws.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'style_slots.dart' show civicGivesOutline;

/// The outline of a part whose own corners take [step]: its style's
/// `shape` when it gives one (drawn as given), else its `borderRadius`,
/// else its `corners`
/// over [step] on every corner, on [t]'s scale. [side] strokes it. An app's corners reach its start corners
/// only with [start], its end ones only with [end]: a surface joined to another
/// at one side (a split button's halves) keeps its joined corners its own.
OutlinedBorder civicShape(
  CivicThemeData t,
  RawStyleOf so,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  bool start = true,
  bool end = true,
}) => civicShapeOf(
  t,
  so,
  RawCorners.all(step),
  side: side,
  start: start,
  end: end,
);

/// The outline of a part whose own corners are [base] (a sheet's top two,
/// say): as [civicShape], an app's corners over [base]; with [bottom] false
/// they reach its top corners alone (a sheet's foot stands on the screen's
/// edge).
OutlinedBorder civicShapeOf(
  CivicThemeData t,
  RawStyleOf so,
  RawCorners base, {
  BorderSide side = BorderSide.none,
  bool start = true,
  bool end = true,
  bool bottom = true,
}) {
  final whole = start && end && bottom;
  final shape = so.shape;
  if (shape != null) {
    final seamed = whole
        ? shape
        : civicSeamed(shape, start: start, end: end, bottom: bottom);
    return side == BorderSide.none ? seamed : seamed.copyWith(side: side);
  }
  if (so.borderRadius case final radius?) {
    final given = RoundedRectangleBorder(borderRadius: radius, side: side);
    return whole
        ? given
        : civicSeamed(given, start: start, end: end, bottom: bottom);
  }
  final given = so.corners;
  final own = given == null || (start && end && bottom)
      ? given
      : RawCorners(
          topStart: start ? given.topStart : null,
          bottomStart: start && bottom ? given.bottomStart : null,
          topEnd: end ? given.topEnd : null,
          bottomEnd: end && bottom ? given.bottomEnd : null,
        );
  final held = own == null ? base : own.over(base);
  return t.shapeScheme.corners.borderOf(held, side: side);
}

/// The outline of a field, a select or a check's box: an app's when its style
/// gives one, else [CivicThemeData.shapeScheme]'s. Null draws it square, as
/// Civic's own scale does.
///
/// Civic's fields are square beside buttons rounded by 4, so a field starts
/// to round where an app's small step passes that, and from 8 is as round as
/// a button. [most] is the roundest it gets: half a field's one line, or a
/// quarter of a check's box, which never turns into a radio.
OutlinedBorder? civicFieldOutline(
  CivicThemeData t,
  RawStyleOf so, {
  required double most,
}) {
  if (civicGivesOutline(so)) return civicShape(t, so, RawCorner.none);
  final corners = t.shapeScheme.corners;
  final own = CivicThemeData.defaultShapeScheme.corners.small;
  final radius = math.min(
    math.min(corners.small, 2 * (corners.small - own)),
    most,
  );
  return radius <= 0
      ? null
      : corners.copyWith(small: radius).border(RawCorner.small);
}

/// [shape] with the corners it doesn't reach squared: its start two unless
/// [start], its end two unless [end], its bottom two unless [bottom]. A part
/// joined to another (a split button's halves) meets it square at the seam,
/// whatever outline an app gives the two. A stadium keeps its round ends
/// where it reaches them; a circle and other outlines stand as they are.
OutlinedBorder civicSeamed(
  OutlinedBorder shape, {
  bool start = true,
  bool end = true,
  bool bottom = true,
}) {
  BorderRadiusDirectional cut(BorderRadiusGeometry radius) {
    final d = switch (radius) {
      final BorderRadiusDirectional d => d,
      _ => () {
        final b = radius.resolve(TextDirection.ltr);
        return BorderRadiusDirectional.only(
          topStart: b.topLeft,
          topEnd: b.topRight,
          bottomStart: b.bottomLeft,
          bottomEnd: b.bottomRight,
        );
      }(),
    };
    return BorderRadiusDirectional.only(
      topStart: start ? d.topStart : Radius.zero,
      bottomStart: start && bottom ? d.bottomStart : Radius.zero,
      topEnd: end ? d.topEnd : Radius.zero,
      bottomEnd: end && bottom ? d.bottomEnd : Radius.zero,
    );
  }

  return switch (shape) {
    RoundedRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    RawCornerBorder(full: false, :final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    // Radii past half its height draw as its round ends.
    StadiumBorder() => RoundedRectangleBorder(
      side: shape.side,
      borderRadius: cut(const BorderRadius.all(Radius.circular(1e4))),
    ),
    _ => shape,
  };
}
