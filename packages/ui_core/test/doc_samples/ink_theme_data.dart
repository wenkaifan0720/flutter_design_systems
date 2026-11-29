// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkThemeData {
  /// Ink's theme, the app's [shapeScheme] held to Ink's limits.
  InkThemeData({RawShapeScheme shapeScheme = const RawShapeScheme()})
    : shapeScheme = shapeLimits.clamp(shapeScheme, look: 'Ink');

  const InkThemeData._(this.shapeScheme);

  /// Ink's design: round or continuous corners, a medium corner from 8 to
  /// 16, a stroke from 1 to 2, no depth.
  static const shapeLimits = RawShapeLimits(
    styles: {RawCornerStyle.round, RawCornerStyle.continuous},
    medium: RawBand(8, 16),
    stroke: RawBand(1, 2),
  );

  final RawShapeScheme shapeScheme;

  /// A card's outline.
  ShapeBorder get card => shapeScheme.corners.border(RawCorner.medium);

  /// Between two held themes, not held again: a spring may pass a band's
  /// end for a moment.
  static InkThemeData lerp(InkThemeData a, InkThemeData b, double t) =>
      InkThemeData._(RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t));
}
