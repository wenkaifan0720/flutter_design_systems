/// The part of a folding screen in which a sheet stands. Inside ui_core; not
/// exported.
library;

import 'dart:ui' show DisplayFeature, DisplayFeatureType;

import 'package:flutter/widgets.dart';

/// The part of the screen in which a sheet stands, clear of the hinge: the one
/// nearest to [anchorPoint], or to the corner [toward] if that is null.
///
/// Held like a book a screen is two halves. Half open on a table it is whole: a
/// sheet lies over the fold, and its content scrolls across. Only a hinge that
/// hides a strip of the screen divides it there. A dialog, which doesn't
/// [lieOverFold], stands in one half there too.
Rect screenPartOf(
  BuildContext context, {
  required AlignmentGeometry toward,
  Offset? anchorPoint,
  bool lieOverFold = true,
}) {
  final size = MediaQuery.sizeOf(context);
  final screen = Offset.zero & size;
  final features = MediaQuery.displayFeaturesOf(context);
  if (features.isEmpty) return screen;
  bool liesAcross(DisplayFeature feature) =>
      lieOverFold &&
      feature.type != DisplayFeatureType.hinge &&
      feature.bounds.left <= 0 &&
      feature.bounds.right >= size.width;
  final parts = DisplayFeatureSubScreen.subScreensInBounds(
    screen,
    DisplayFeatureSubScreen.avoidBounds(
      MediaQueryData(
        displayFeatures: [
          for (final feature in features)
            if (!liesAcross(feature)) feature,
        ],
      ),
    ),
  );
  final point =
      anchorPoint ??
      toward.resolve(Directionality.maybeOf(context)).alongSize(size);
  final near = Offset(
    point.dx.clamp(0, size.width),
    point.dy.clamp(0, size.height),
  );
  double away(Rect part) =>
      (near -
              Offset(
                near.dx.clamp(part.left, part.right),
                near.dy.clamp(part.top, part.bottom),
              ))
          .distanceSquared;
  return parts.fold(
    parts.first,
    (nearest, part) => away(part) < away(nearest) ? part : nearest,
  );
}

/// The space round [part] on a screen of [size].
EdgeInsets roundPart(Rect part, Size size) => EdgeInsets.fromLTRB(
  part.left,
  part.top,
  size.width - part.right,
  size.height - part.bottom,
);
