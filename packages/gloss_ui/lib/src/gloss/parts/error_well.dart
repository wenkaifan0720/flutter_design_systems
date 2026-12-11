/// How a Gloss well says it is in error, in its material and with no rim.
library;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [well] as it stands while its [error] shows; as it is otherwise.
///
/// A ruby gel lies under the well's glaze, deepest toward its foot where the
/// light collects, and a soft ruby light glows up from that foot; while the
/// keys are on it ([focused]) the red light comes on inside, as the jade one
/// does in a well that is fine. The rim stays as it is at rest: the message
/// under the part says what is wrong. A small socket (a checkbox's, a radio's)
/// holds the gel [deep]er, so that so small a floor still reads ruby.
GlossSurfaceDecoration glossErrorWell(
  GlossSurfaceDecoration well,
  GlossColors colors, {
  required bool error,
  required bool focused,
  double deep = 1,
}) {
  if (!error) return well;
  final day = colors.brightness == Brightness.light;
  Color gel(Color floor, double depth) => Color.lerp(
    floor,
    colors.dangerFill.withValues(alpha: floor.a),
    (depth * deep).clamp(0.0, 1.0),
  )!;
  return well.copyWith(
    top: gel(well.top, day ? 0.07 : 0.1),
    middle: gel(well.middle, day ? 0.13 : 0.16),
    bottom: gel(well.bottom, day ? 0.22 : 0.26),
    glow: colors.dangerTop.withValues(
      alpha: ((day ? 0.2 : 0.24) + (focused ? 0.2 * deep : 0)).clamp(0.0, 1.0),
    ),
    focus: colors.danger.withValues(alpha: focused ? 1 : 0),
  );
}
