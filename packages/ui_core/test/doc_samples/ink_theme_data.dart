// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkThemeData {
  /// Ink's theme: the app's [shapeScheme], drawn as given.
  const InkThemeData({this.shapeScheme = const RawShapeScheme()});

  /// Ink's design, for its docs and an editor's sliders: round or
  /// continuous corners, a medium corner from 8 to 16, a stroke from 1 to 2.
  /// Nothing holds an app's scheme to it.
  static const shapeRanges = RawShapeRanges(
    styles: {RawCornerStyle.round, RawCornerStyle.continuous},
    medium: RawBand(8, 16),
    stroke: RawBand(1, 2),
  );

  final RawShapeScheme shapeScheme;

  /// A card's outline.
  ShapeBorder get card => shapeScheme.corners.border(RawCorner.medium);

  static InkThemeData lerp(InkThemeData a, InkThemeData b, double t) =>
      InkThemeData(
        shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      );
}
