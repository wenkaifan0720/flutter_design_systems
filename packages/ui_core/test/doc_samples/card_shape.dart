// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// An app: a card with two diagonal corners cut, the others square.
const cut = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  ),
);

// A design system's card: an app's shape as given, else its radii in its
// corner style, else its steps over the card's own (medium), on its
// scale. The default card (nothing given) keeps its medium step.
ShapeBorder cardShape(RawShapeScheme scheme, RawStyle? style) {
  final resolved = RawStyleOf([style], const {});
  final radius = resolved.borderRadius;
  if (resolved.shape case final shape?) return shape;
  if (radius != null) {
    return RawCornerBorder(style: scheme.corners.style, borderRadius: radius);
  }
  const own = RawCorners.all(RawCorner.medium);
  return scheme.corners.borderOf(
    (resolved.corners ?? const RawCorners()).over(own),
  );
}
