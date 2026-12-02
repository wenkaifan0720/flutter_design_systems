/// The outline a shaped part of Expressive draws: its style's `shape`, or
/// its own outline with an app's `corners` over it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../shape.dart';
import '../theme.dart';

/// The outline of a part whose own outline is [own] for [states]: [style]'s
/// `shape` when it gives one (drawn as given), else [own] with [style]'s
/// `corners` over it ([expressiveCornersOver]).
///
/// ```dart
/// expressiveOutline(context.expressiveTheme, const ExpressiveComponentThemeData(), const {}, context.expressiveTheme.shapes.medium)
/// ```
OutlinedBorder expressiveOutline(
  ExpressiveThemeData t,
  ExpressiveComponentThemeData style,
  Set<WidgetState> states,
  OutlinedBorder own, {
  ExpressiveOuterCorners reach = ExpressiveOuterCorners.all,
}) =>
    style.outlineIn(t, states, side: own.side) ??
    expressiveCornersOver(t, style.corners?.resolve(states), own, reach: reach);

/// [radius] in [t]'s corner style (`shapeScheme.corners.style`), every
/// corner as given: the outline a style's `borderRadius` draws.
///
/// ```dart
/// expressiveRadiusOutline(context.expressiveTheme, const BorderRadius.all(Radius.circular(12)))
/// ```
OutlinedBorder expressiveRadiusOutline(
  ExpressiveThemeData t,
  BorderRadiusGeometry radius, {
  BorderSide side = BorderSide.none,
}) => switch (t.shapeScheme.corners.style) {
  RawCornerStyle.round => RoundedRectangleBorder(
    side: side,
    borderRadius: radius,
  ),
  final style => RawCornerBorder(
    side: side,
    style: style,
    borderRadius: radius,
  ),
};

/// The outline a style gives a part.
extension ExpressiveStyleOutline on ExpressiveComponentThemeData {
  /// The outline this style gives for [states]: its `shape`, drawn as
  /// given, else its `borderRadius` in [t]'s corner style (on [side]), else
  /// null, the part keeping its own.
  ///
  /// ```dart
  /// const ExpressiveComponentThemeData().outlineIn(context.expressiveTheme, const {})
  /// ```
  OutlinedBorder? outlineIn(
    ExpressiveThemeData t,
    Set<WidgetState> states, {
    BorderSide side = BorderSide.none,
  }) {
    final shape = this.shape?.resolve(states);
    if (shape != null) return shape;
    final radius = borderRadius?.resolve(states);
    return radius == null
        ? null
        : expressiveRadiusOutline(t, radius, side: side);
  }
}

/// [own] with [given] over it: each corner [given] names, on the corners
/// [reach] allows, drawn at that step of [t]'s scale; every other corner keeps [own]'s, so a press
/// or selection morph still runs on it. Start and end follow the text
/// direction. A circle takes them as a capsule does (its corners full); an
/// outline with no corners of its own to replace (a library shape) stays as
/// it is.
///
/// ```dart
/// expressiveCornersOver(context.expressiveTheme, const RawCorners(bottomStart: RawCorner.none, bottomEnd: RawCorner.none), context.expressiveTheme.shapes.medium)
/// ```
OutlinedBorder expressiveCornersOver(
  ExpressiveThemeData t,
  RawCorners? given,
  OutlinedBorder own, {
  ExpressiveOuterCorners reach = ExpressiveOuterCorners.all,
}) {
  final reached = reach.of(given);
  if (reached == null || reached.isEmpty) return own;
  final base = switch (own) {
    ExpressiveCornerBorder() => own,
    StadiumBorder(:final side) ||
    CircleBorder(:final side) => ExpressiveCornerBorder.all(
      const ExpressiveCornerSize.fraction(.5),
      side: side,
    ),
    _ => null,
  };
  if (base == null) return own;
  final held = reached;
  ExpressiveCornerSize at(RawCorner? step, ExpressiveCornerSize kept) =>
      step == null ? kept : t.shapes.corner(_step(step)).topStart;
  return ExpressiveCornerBorder(
    side: base.side,
    style: base.style,
    keepsBody: base.keepsBody,
    topStart: at(held.topStart, base.topStart),
    topEnd: at(held.topEnd, base.topEnd),
    bottomEnd: at(held.bottomEnd, base.bottomEnd),
    bottomStart: at(held.bottomStart, base.bottomStart),
  );
}

ExpressiveCorner _step(RawCorner step) => switch (step) {
  RawCorner.none => ExpressiveCorner.none,
  RawCorner.extraSmall => ExpressiveCorner.extraSmall,
  RawCorner.small => ExpressiveCorner.small,
  RawCorner.medium => ExpressiveCorner.medium,
  RawCorner.large => ExpressiveCorner.large,
  RawCorner.extraLarge => ExpressiveCorner.extraLarge,
  RawCorner.full => ExpressiveCorner.full,
};
