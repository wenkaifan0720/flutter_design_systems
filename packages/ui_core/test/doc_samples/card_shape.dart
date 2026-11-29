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

// A look's card: the corners given, held to the look's limits, drawn in its
// scale. The default card (no override) keeps its medium step.
ShapeBorder cardShape(
  RawShapeScheme scheme,
  RawShapeLimits limits,
  RawStyle? style,
) {
  final look = RawStyleOf([style], const {});
  final corners = limits.clampCorners(
    look.corners,
    base: const RawCorners.all(RawCorner.medium),
    look: 'Ink',
  );
  return look.shape ?? scheme.corners.borderOf(corners);
}
