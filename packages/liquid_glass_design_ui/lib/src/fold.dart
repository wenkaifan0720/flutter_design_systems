import 'dart:ui' show DisplayFeature, DisplayFeatureType;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/widgets.dart';

import 'over_all.dart' show foldsOver, sizeOver;

// A phone that folds. Held like a book its screen is two halves, and what opens stands in one of them; half open on a table it is whole, as Apple's
// is, unless a hinge hides a strip of it.
//
// Nothing here is exported.

/// The part of a [screen] with [features] across it in which a sheet stands, as ui_core's sheets do: the one nearest to [anchorPoint], or else to
/// the corner [toward].
///
/// Over a fold that lies across the screen a sheet goes from one half to the other.
Rect sheetPart(
  Size screen,
  List<DisplayFeature> features, {
  required Alignment toward,
  Offset? anchorPoint,
}) {
  bool liesAcross(DisplayFeature feature) =>
      feature.type != DisplayFeatureType.hinge &&
      feature.bounds.left <= 0 &&
      feature.bounds.right >= screen.width;
  return _nearest(screen, [
    for (final feature in features)
      if (!liesAcross(feature)) feature,
  ], anchorPoint ?? toward.alongSize(screen));
}

/// The half of a folding screen that [at] is in, for a popover or a menu of something there, in the overlay in which it opens from [context]; null
/// where no fold divides the screen.
///
/// It is small beside a sheet, and on a table it stands over the fold or under it, as the menu of an iPhone's Photos does.
Rect? halfAt(BuildContext context, Offset at) {
  final folds = foldsOver(context);
  if (folds.isEmpty) return null;
  final screen = sizeOver(context), half = _nearest(screen, folds, at);
  return half.size == screen ? null : half;
}

Rect _nearest(Size screen, List<DisplayFeature> features, Offset point) {
  final all = Offset.zero & screen;
  // A part of an app that is shown smaller has the app's folds, and not all of them lie in it.
  final folds = [
    for (final feature in features)
      if (feature.bounds.left < screen.width &&
          feature.bounds.top < screen.height)
        feature,
  ];
  if (folds.isEmpty) return all;
  final near = Offset(
    clampDouble(point.dx, 0, screen.width),
    clampDouble(point.dy, 0, screen.height),
  );
  double away(Rect part) =>
      (near -
              Offset(
                clampDouble(near.dx, part.left, part.right),
                clampDouble(near.dy, part.top, part.bottom),
              ))
          .distanceSquared;
  return DisplayFeatureSubScreen.subScreensInBounds(
    all,
    DisplayFeatureSubScreen.avoidBounds(MediaQueryData(displayFeatures: folds)),
  ).fold(null, (Rect? nearest, part) {
    return nearest == null || away(part) < away(nearest) ? part : nearest;
  })!;
}
