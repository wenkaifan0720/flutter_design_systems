// How Fluent 2's parts read an app's relief: a style's `shadows` as given,
// else its `depth` as a multiple of the part's own elevation.
import 'package:flutter/widgets.dart';

import '../styled.dart';

/// The shadows a part whose own elevation is [own] casts under [look]: the
/// style's `shadows` as given (they win); else [own] at the style's
/// `depth` (0 flat, 1 Fluent's own, 2 twice as deep); else [own].
List<BoxShadow>? fluent2Shadows(Fluent2StyleOf look, List<BoxShadow>? own) {
  final given = look.shadows;
  if (given != null) return given;
  final depth = look.depth;
  if (depth == null || own == null) return own;
  if (depth <= 0) return const [];
  return [for (final s in own) s.scale(depth)];
}

/// [child] over [shadows] cast in [radius]; [child] alone when there are
/// none.
Widget fluent2Cast(
  List<BoxShadow>? shadows,
  BorderRadiusGeometry radius,
  Widget child,
) => shadows == null || shadows.isEmpty
    ? child
    : DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
        child: child,
      );
