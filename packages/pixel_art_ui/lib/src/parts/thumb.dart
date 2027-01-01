import 'dart:ui' show Color;

import '../grid/canvas.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';

/// The thumb of a switch or a slider.
extension PixelThumb on PixelCanvas {
  /// Draws a round thumb of ten art pixels at [dx] and [dy].
  ///
  /// It is light on a dark page too, where the surfaces are dark: what is
  /// [hovered] or [held] is a shade of that.
  void thumb({
    required PixelColors colors,
    required Color outline,
    required bool bevels,
    bool disabled = false,
    bool hovered = false,
    bool held = false,
    int dx = 0,
    int dy = 0,
  }) {
    final surface = colors.surface;
    final (rest, over, down, shade) = colors.isDark
        ? const (
            Color(0xFFF4F4FF),
            Color(0xFFE5E6F8),
            Color(0xFFD6D8F0),
            Color(0xFFB8BCE0),
          )
        : (
            surface.light,
            Color.lerp(surface.light, surface.face, 0.5)!,
            surface.shade,
            colors.well.band,
          );
    final round = PixelShape.box(10, 10, PixelCorners.large);
    shape(
      round,
      disabled
          ? colors.well.face
          : held
          ? down
          : hovered
          ? over
          : rest,
      dx: dx,
      dy: dy,
    );
    if (bevels && !disabled) {
      final (light, under) = round.erode().bevel(rtl: rtl);
      runs(light, const Color(0xFFFFFFFF), dx: dx, dy: dy);
      runs(under, shade, dx: dx, dy: dy);
    }
    runs(
      round.outline(),
      disabled ? colors.textFaint : outline,
      dx: dx,
      dy: dy,
    );
  }
}
