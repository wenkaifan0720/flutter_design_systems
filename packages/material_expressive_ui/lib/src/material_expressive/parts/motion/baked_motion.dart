/// Resolves a baked theme’s motion scheme into [ExpressiveMotion] using the
/// Material Expressive and Standard spring tokens.
library;

import 'package:flutter/widgets.dart';

import '../../motion.dart';
import '../../theme.dart';
import '../themes/baked_theme.dart';
import '../../internal/tokens/expressive_motion_tokens.g.dart';
import '../../internal/tokens/standard_motion_tokens.g.dart';
import '../../internal/tokens/token_types.g.dart';

/// What a theme bakes for its motion: the `theme.json` motion scheme.
@immutable
class ExpressiveBakedMotion {
  /// A baked motion of the given [scheme].
  const ExpressiveBakedMotion({required this.scheme});

  /// The motion scheme: `expressive` or `standard`.
  final String scheme;
}

/// [baked]'s motion in [brightness]. A theme's motion carries its scheme
/// only; Reduce Motion and a pinned Standard subtree are read where a
/// component runs (`ExpressiveMotion.of`).
ExpressiveMotion expressiveResolveMotion(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) => ExpressiveMotion(
  scheme: ExpressiveMotionScheme.values.byName(baked.motion.scheme),
);

/// The generated spring token of [key] in [scheme]: Compose's
/// `ExpressiveMotionTokens` or `ExpressiveStandardMotionTokens`.
ExpressiveSpringSpec expressiveSpringTokenOf(
  ExpressiveMotionScheme scheme,
  ExpressiveMotionKey key,
) => switch (scheme) {
  ExpressiveMotionScheme.expressive => ExpressiveMotionTokens.of(key),
  ExpressiveMotionScheme.standard => ExpressiveStandardMotionTokens.of(key),
  ExpressiveMotionScheme.none => _snap,
};

/// A spring that settles within a frame: critically damped, stiff enough
/// that a 60 Hz frame (16 ms) is sixteen of its time constants.
const ExpressiveSpringSpec _snap = ExpressiveSpringSpec(
  dampingRatio: 1,
  stiffness: 1000000,
);

/// Whether [key] is a spatial spring (it moves, resizes or reshapes) rather
/// than an effects spring (opacity, colour): Compose's `*Spatial` versus
/// `*Effects` members of `MotionSchemeKeyTokens`.
bool expressiveIsSpatialKey(ExpressiveMotionKey key) => switch (key) {
  ExpressiveMotionKey.fastSpatial ||
  ExpressiveMotionKey.defaultSpatial ||
  ExpressiveMotionKey.slowSpatial => true,
  ExpressiveMotionKey.fastEffects ||
  ExpressiveMotionKey.defaultEffects ||
  ExpressiveMotionKey.slowEffects => false,
};
