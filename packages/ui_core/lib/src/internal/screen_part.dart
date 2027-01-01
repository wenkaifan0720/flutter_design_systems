/// The part of a folding screen in which a sheet or a popover stands. Inside
/// ui_core; not exported.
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
  return _nearest(
    _partsOf(screen, [
      for (final feature in features)
        if (!liesAcross(feature)) feature,
    ]),
    anchorPoint ??
        toward.resolve(Directionality.maybeOf(context)).alongSize(size),
    screen,
  );
}

/// The half of a folding screen that [anchor] is in, for a popover of it; null
/// where nothing divides the screen. Both are in the coordinates of [overlay],
/// and [view] is its media query.
///
/// Half open on a table a popover keeps to one half too. A sheet goes over the
/// fold there, as it is large and its content scrolls across.
Rect? screenHalfOf(
  Rect anchor, {
  required RenderObject? overlay,
  required MediaQueryData? view,
  required TextDirection textDirection,
}) {
  if (view == null || view.displayFeatures.isEmpty || overlay == null) {
    return null;
  }
  // The folds are those of the screen that [view] describes. An overlay beside
  // a side bar is a part of it, and that screen may be a frame in a page. This
  // runs during layout, where a box tells its constraints but not its size.
  RenderObject? box = overlay;
  while (box is! RenderBox ||
      !box.constraints.isTight ||
      box.constraints.biggest != view.size) {
    box = box?.parent;
    if (box == null) return null;
  }
  final screen = Offset.zero & view.size;
  final parts = _partsOf(screen, view.displayFeatures);
  if (parts.length < 2) return null;
  // The first of two that are as near: the one where reading starts.
  if (textDirection == TextDirection.rtl) {
    parts.sort((a, b) => b.left.compareTo(a.left));
  }
  final toScreen = overlay.getTransformTo(box);
  final half = _nearest(
    parts,
    MatrixUtils.transformPoint(toScreen, anchor.center),
    screen,
  );
  return MatrixUtils.inverseTransformRect(toScreen, half);
}

List<Rect> _partsOf(Rect screen, List<DisplayFeature> features) =>
    DisplayFeatureSubScreen.subScreensInBounds(
      screen,
      DisplayFeatureSubScreen.avoidBounds(
        MediaQueryData(displayFeatures: features),
      ),
    ).toList();

// The one of [parts] nearest to [point], which may lie outside the [screen].
Rect _nearest(List<Rect> parts, Offset point, Rect screen) {
  final near = Offset(
    point.dx.clamp(0, screen.width),
    point.dy.clamp(0, screen.height),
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
