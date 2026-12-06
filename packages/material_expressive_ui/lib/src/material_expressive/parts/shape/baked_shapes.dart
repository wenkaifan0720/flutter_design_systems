/// Resolves the generated corner scale into [ExpressiveShapes]. The scale
/// stores symbolic shape tokens so each theme can supply its own corner
/// sizes.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../shape.dart';
import '../themes/baked_theme.dart';
import '../../internal/tokens/token_types.g.dart';

export '../../internal/tokens/shape_tokens.g.dart' show ExpressiveShapeTokens;

/// What a theme bakes for its shapes: the corners of each themeable step
/// of the scale.
@immutable
class ExpressiveBakedShapes {
  /// Baked shapes with the given corners for each step.
  const ExpressiveBakedShapes({
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.largeIncreased,
    required this.extraLarge,
    required this.extraLargeIncreased,
    required this.extraExtraLarge,
  });

  /// The corners of the extra-small step.
  final ExpressiveCornersToken extraSmall;

  /// The corners of the small step.
  final ExpressiveCornersToken small;

  /// The corners of the medium step.
  final ExpressiveCornersToken medium;

  /// The corners of the large step.
  final ExpressiveCornersToken large;

  /// The corners of the large-increased step.
  final ExpressiveCornersToken largeIncreased;

  /// The corners of the extra-large step.
  final ExpressiveCornersToken extraLarge;

  /// The corners of the extra-large-increased step.
  final ExpressiveCornersToken extraLargeIncreased;

  /// The corners of the extra-extra-large step.
  final ExpressiveCornersToken extraExtraLarge;
}

/// Compose's default corner scale, `ShapeDefaults`: what every theme bakes
/// today.
const ExpressiveBakedShapes expressiveComposeDefaultShapes =
    ExpressiveBakedShapes(
      extraSmall: ExpressiveShapeTokens.cornerExtraSmall,
      small: ExpressiveShapeTokens.cornerSmall,
      medium: ExpressiveShapeTokens.cornerMedium,
      large: ExpressiveShapeTokens.cornerLarge,
      largeIncreased: ExpressiveShapeTokens.cornerLargeIncreased,
      extraLarge: ExpressiveShapeTokens.cornerExtraLarge,
      extraLargeIncreased: ExpressiveShapeTokens.cornerExtraLargeIncreased,
      extraExtraLarge: ExpressiveShapeTokens.cornerExtraExtraLarge,
    );

/// One token corner as a corner size: a length, or a share of the shorter
/// side (Compose's `CornerSize(percent)`).
ExpressiveCornerSize _cornerSizeOf(ExpressiveCornerToken corner) =>
    switch (corner) {
      ExpressiveCornerDp(:final dp) => ExpressiveCornerSize.dp(dp),
      ExpressiveCornerPercent(:final percent) => ExpressiveCornerSize.fraction(
        percent / 100,
      ),
    };

/// [corners] as a border: a step of the theme's scale, so it keeps a
/// part's body ([ExpressiveCornerBorder.keepsBody]).
ExpressiveCornerBorder _cornerBorderOf(ExpressiveCornersToken corners) =>
    ExpressiveCornerBorder(
      topStart: _cornerSizeOf(corners.topStart),
      topEnd: _cornerSizeOf(corners.topEnd),
      bottomEnd: _cornerSizeOf(corners.bottomEnd),
      bottomStart: _cornerSizeOf(corners.bottomStart),
      keepsBody: true,
    );

/// [baked]'s five corner steps as a scheme: each step's start corner, in
/// logical pixels (every baked theme's corners are round and alike).
RawShapeScheme expressiveResolveShapeScheme(ExpressiveBakedTheme baked) {
  final s = baked.shapes;
  double dp(ExpressiveCornersToken corners) => switch (corners.topStart) {
    ExpressiveCornerDp(:final dp) => dp,
    ExpressiveCornerPercent() => 0,
  };
  return RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: dp(s.extraSmall),
      small: dp(s.small),
      medium: dp(s.medium),
      large: dp(s.large),
      extraLarge: dp(s.extraLarge),
    ),
  );
}

/// [baked]'s shape scale in [brightness] (shapes do not vary with it).
ExpressiveShapes expressiveResolveShapes(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) {
  final s = baked.shapes;
  return ExpressiveShapes(
    none: const ExpressiveCornerBorder(),
    extraSmall: _cornerBorderOf(s.extraSmall),
    small: _cornerBorderOf(s.small),
    medium: _cornerBorderOf(s.medium),
    large: _cornerBorderOf(s.large),
    largeIncreased: _cornerBorderOf(s.largeIncreased),
    extraLarge: _cornerBorderOf(s.extraLarge),
    extraLargeIncreased: _cornerBorderOf(s.extraLargeIncreased),
    extraExtraLarge: _cornerBorderOf(s.extraExtraLarge),
    full: _cornerBorderOf(ExpressiveShapeTokens.cornerFull),
  );
}
