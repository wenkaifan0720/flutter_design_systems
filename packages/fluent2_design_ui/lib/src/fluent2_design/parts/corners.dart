// How Fluent 2's parts read an app's per-part corners: a style's
// `corners` over the part's own, drawn in the theme's corner scale.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../styled.dart';
import '../theme.dart';

/// [corners] over a part's own [own], every step as given; null when
/// [corners] names none (the part draws its own corners).
RawCorners? fluent2PartCorners(
  Fluent2ThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  if (corners == null || corners.isEmpty) return null;
  return corners.over(RawCorners.all(own));
}

/// The outline [corners] draw on a part whose own step is [own], each corner
/// at its step in [t]'s scale, start and end as the part reads; null when
/// [corners] names none.
OutlinedBorder? fluent2CornersOutline(
  Fluent2ThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  final drawn = fluent2PartCorners(t, corners, own);
  return drawn == null ? null : t.shapeScheme.corners.borderOf(drawn);
}

/// The outline [radius] draws: each corner at its radius, cut in [t]'s corner
/// style; null when [radius] is null (the part draws its own corners).
OutlinedBorder? fluent2RadiusOutline(
  Fluent2ThemeData t,
  BorderRadiusGeometry? radius,
) => radius == null
    ? null
    : RawCornerBorder(style: t.shapeScheme.corners.style, borderRadius: radius);

/// [outer] for a surface [by] inside it (a switch's thumb in its track, a
/// radio's dot in its ring, a chosen plate in its strip), drawn on the
/// inner surface's own rect: its corners run concentric with [outer]'s. An
/// outline ui_core cannot inset is drawn as given.
OutlinedBorder fluent2Within(OutlinedBorder outer, EdgeInsetsGeometry by) =>
    RawCornerBorder.maybeFrom(outer)?.inset(by) ?? outer;

/// The radius [step] stands for in [t]'s scale on a part [height] tall: a
/// full corner is half the height.
Radius fluent2StepRadius(Fluent2ThemeData t, RawCorner? step, double height) =>
    switch (step) {
      null || RawCorner.none => Radius.zero,
      RawCorner.full => Radius.circular(height / 2),
      _ => Radius.circular(t.shapeScheme.corners.radius(step)),
    };

/// [corners] as radii on a part [height] tall, those whose flag is false
/// left square: what a joined part (a split button's half, a sheet's top
/// edge) draws.
BorderRadiusDirectional fluent2CornerRadii(
  Fluent2ThemeData t,
  RawCorners corners,
  double height, {
  bool topStart = true,
  bool topEnd = true,
  bool bottomStart = true,
  bool bottomEnd = true,
}) => BorderRadiusDirectional.only(
  topStart: topStart
      ? fluent2StepRadius(t, corners.topStart, height)
      : Radius.zero,
  topEnd: topEnd ? fluent2StepRadius(t, corners.topEnd, height) : Radius.zero,
  bottomStart: bottomStart
      ? fluent2StepRadius(t, corners.bottomStart, height)
      : Radius.zero,
  bottomEnd: bottomEnd
      ? fluent2StepRadius(t, corners.bottomEnd, height)
      : Radius.zero,
);

/// What Fluent 2's parts read of their corners.
extension Fluent2CornerReading on Fluent2StyleOf {
  /// The outline a part whose own step is [own] draws: a layer's `shape`
  /// as given (it wins); else a layer's `borderRadius`, cut in [t]'s corner
  /// style; else a layer's `corners` over the part's own, drawn in [t]'s
  /// scale. A layer that names a radius or corners in other states draws
  /// the part's own here as the same kind of outline, so a change of
  /// corners eases. Null when no layer names any (the part draws its own
  /// corner).
  OutlinedBorder? outline(Fluent2ThemeData t, RawCorner own) {
    final drawn =
        shape ??
        fluent2RadiusOutline(t, borderRadius) ??
        fluent2CornersOutline(t, corners, own);
    if (drawn != null) return drawn;
    return layers.any((l) => l?.corners != null || l?.borderRadius != null)
        ? t.shapeScheme.corners.border(own)
        : null;
  }

  /// The corners a layer names over the part's own [own]; null when a
  /// layer's `shape` or `borderRadius` wins or none names corners.
  RawCorners? partCorners(Fluent2ThemeData t, RawCorner own) =>
      shape != null || borderRadius != null
      ? null
      : fluent2PartCorners(t, corners, own);
}

/// [outer] drawn [by] inside its border: each corner [by] less, never under
/// none, so the inner line stays concentric with the outer one.
BorderRadius fluent2InnerRadii(
  BorderRadiusGeometry outer,
  double by,
  TextDirection direction,
) {
  final r = outer.resolve(direction);
  Radius less(Radius x) => Radius.elliptical(
    x.x - by > 0 ? x.x - by : 0,
    x.y - by > 0 ? x.y - by : 0,
  );
  return BorderRadius.only(
    topLeft: less(r.topLeft),
    topRight: less(r.topRight),
    bottomLeft: less(r.bottomLeft),
    bottomRight: less(r.bottomRight),
  );
}
