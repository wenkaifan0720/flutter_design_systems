import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/shape.dart';
import 'colors.dart';

/// The state a raised key is drawn in.
///
/// {@category Grid}
enum PixelKeyState {
  /// At rest on its band.
  rest,

  /// Under a pointer: its face one step lighter.
  hover,

  /// Pressed: sunk the depth of its band.
  pressed,

  /// Held down (a selected toggle): half sunk.
  latched,

  /// Off: a flat dithered face, no band.
  disabled,
}

/// Pixel's materials, drawn in whole art pixels: raised keys, sunken wells,
/// windows and the focus brackets.
///
/// ```dart
/// PixelPaint(
///   minSize: (24, 20),
///   painter: (canvas) => canvas.key(colors.fill, colors: colors, effects: effects),
///   child: label,
/// )
/// ```
///
/// {@category Grid}
extension PixelMaterials on PixelCanvas {
  /// A raised key of [ramp]: a face on a front band [front] art pixels deep
  /// ([PixelEffects.band] when null), its bevel lit from the top start,
  /// outlined in its edge (or [edge]). A press sinks it into its band.
  void key(
    PixelRamp ramp, {
    required PixelColors colors,
    required PixelEffects effects,
    List<int> corner = PixelCorners.medium,
    PixelKeyState state = PixelKeyState.rest,
    Color? edge,
    int? front,
    int x = 0,
    int y = 0,
    int? w,
    int? h,
  }) {
    final ww = w ?? width, hh = h ?? height;
    final band = front ?? effects.band;
    final s = PixelShape.box(ww, hh - band, corner);
    if (state == PixelKeyState.disabled) {
      shape(s, colors.well.face, dx: x, dy: y + band);
      ditherShape(s, colors.background, 6, dx: x, dy: y + band);
      runs(s.outline(), colors.textFaint, dx: x, dy: y + band);
      return;
    }
    final line = edge ?? ramp.edge;
    final sink = switch (state) {
      PixelKeyState.pressed => band,
      PixelKeyState.latched => band ~/ 2,
      _ => 0,
    };
    if (band > 0 && sink < band) {
      shape(s, ramp.band, dx: x, dy: y + band);
      runs(s.outline(), line, dx: x, dy: y + band);
    }
    final face = switch (state) {
      PixelKeyState.hover => _hoverFace(ramp),
      PixelKeyState.pressed || PixelKeyState.latched => ramp.shade,
      _ => ramp.face,
    };
    shape(s, face, dx: x, dy: y + sink);
    if (effects.bevels) {
      final (light, shade) = s.erode().bevel(rtl: rtl);
      if (state == PixelKeyState.pressed || state == PixelKeyState.latched) {
        runs(light, ramp.band, dx: x, dy: y + sink);
      } else {
        runs(light, ramp.light, dx: x, dy: y + sink);
        runs(shade, ramp.shade, dx: x, dy: y + sink);
      }
    }
    runs(s.outline(), line, dx: x, dy: y + sink);
  }

  /// A key's face under a pointer: halfway to its light, or as near as keeps
  /// the words on it as readable as at rest (4.5:1, or the rest's own when
  /// that is less).
  static Color _hoverFace(PixelRamp ramp) {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
    }

    final floor = math.min(4.5, contrast(ramp.onFace, ramp.face));
    for (var t = 0.5; t > 0; t -= 0.1) {
      final face = Color.lerp(ramp.face, ramp.light, t)!;
      if (contrast(ramp.onFace, face) >= floor) return face;
    }
    return ramp.face;
  }

  /// A sunken well (a field, a track, an empty box): the shade on its top
  /// start, the light on its bottom end, outlined in the well's edge (or
  /// [edge]), filled with its face (or [fill]). In error its edge is the
  /// danger colour, doubled inside.
  void well({
    required PixelColors colors,
    required PixelEffects effects,
    List<int> corner = PixelCorners.medium,
    bool hovered = false,
    bool disabled = false,
    bool error = false,
    Color? fill,
    Color? edge,
    int x = 0,
    int y = 0,
    int? w,
    int? h,
  }) {
    final s = PixelShape.box(w ?? width, h ?? height, corner);
    final ramp = colors.well;
    final line = disabled
        ? colors.textFaint
        : (error ? colors.danger.face : edge ?? ramp.edge);
    shape(s, fill ?? (hovered ? ramp.light : ramp.face), dx: x, dy: y);
    if (effects.bevels && !disabled) {
      final (light, shade) = s.erode().bevel(rtl: rtl);
      runs(light, ramp.band, dx: x, dy: y);
      runs(shade, ramp.light, dx: x, dy: y);
    }
    if (disabled) ditherShape(s, colors.background, 8, dx: x, dy: y);
    runs(s.outline(), line, dx: x, dy: y);
    if (error && !disabled) {
      runs(s.erode().outline(), colors.danger.light, dx: x, dy: y);
    }
  }

  /// A window (a card, a dialog, a menu, a toast) of [ramp] (the surface's
  /// by default): an outline, an inner rim, the light falling from its top
  /// in three dither steps, and a drop under it, at [PixelEffects.full]. A
  /// [double] frame adds a second outline two pixels in. [lightDepth]
  /// keeps the light within that many rows of the top (a menu's, over its
  /// first row only); null spreads it over the window's height.
  void window({
    required PixelColors colors,
    required PixelEffects effects,
    PixelRamp? ramp,
    List<int> corner = PixelCorners.large,
    PixelKeyState state = PixelKeyState.rest,
    bool double = false,
    bool raised = true,
    Color? edge,
    int? lightDepth,
    int x = 0,
    int y = 0,
    int? w,
    int? h,
  }) {
    final r = ramp ?? colors.surface;
    final ww = w ?? width, hh = h ?? height;
    final drop = raised && effects.light ? 2 : 0;
    final sink = state == PixelKeyState.pressed ? drop : 0;
    final s = PixelShape.box(ww, hh - drop, corner);
    final line = edge ?? r.edge;
    if (drop > 0 && sink == 0) {
      shape(s, r.band, dx: x, dy: y + drop);
      runs(s.outline(), line, dx: x, dy: y + drop);
    }
    final face = switch (state) {
      PixelKeyState.hover => Color.lerp(r.face, r.light, 0.5)!,
      PixelKeyState.pressed => r.shade,
      _ => r.face,
    };
    shape(s, face, dx: x, dy: y + sink);
    if (effects.light && state != PixelKeyState.pressed) {
      // The light from the top. By night it is a near step of the face, so
      // the dither reads as a tone, not as grain, on a small screen.
      final ink = colors.isDark ? Color.lerp(r.face, r.light, 0.4)! : r.light;
      final rows = lightDepth == null || lightDepth > s.height
          ? s.height
          : lightDepth;
      for (final (a, b, level) in const [
        (0.0, 0.12, 10),
        (0.12, 0.26, 6),
        (0.26, 0.42, 2),
      ]) {
        final part = s.rows((rows * a).round(), (rows * b).round());
        ditherShape(part, ink, level, dx: x, dy: y + sink);
      }
    }
    if (effects != PixelEffects.plain) {
      runs(
        s.erode().outline(),
        colors.isDark ? r.band : r.light,
        dx: x,
        dy: y + sink,
      );
    }
    runs(s.outline(), line, dx: x, dy: y + sink);
    if (double) runs(s.inset(2).outline(), line, dx: x, dy: y + sink);
  }

  /// Pixel's focus: four corner brackets [gap] art pixels round the rect at
  /// [x], [y], [w] by [h], [arm] pixels long, each with a one-pixel shadow so
  /// it reads on any ground; [frame] breathes them a pixel out.
  void brackets(
    int x,
    int y,
    int w,
    int h, {
    required Color color,
    required Color shadow,
    int gap = 1,
    int arm = 3,
    int frame = 0,
  }) {
    final g = gap + frame;
    final x0 = x - g - 1, y0 = y - g - 1, x1 = x + w + g, y1 = y + h + g;
    void corner(int cx, int cy, int sx, int sy, Color ink, int d) {
      rect(sx > 0 ? cx + d : cx - arm + 1 + d, cy + d, arm, 1, ink);
      rect(cx + d, sy > 0 ? cy + d : cy - arm + 1 + d, 1, arm, ink);
    }

    for (final pass in const [1, 0]) {
      final ink = pass == 1 ? shadow : color;
      corner(x0, y0, 1, 1, ink, pass);
      corner(x1, y0, -1, 1, ink, pass);
      corner(x0, y1, 1, -1, ink, pass);
      corner(x1, y1, -1, -1, ink, pass);
    }
  }

  /// A dotted rule: every [step]th art pixel along [w] from [x], from the
  /// start edge.
  void dots(int x, int y, int w, Color color, {int step = 2}) {
    for (var i = 0; i < w; i += step) {
      startRect(x + i, y, 1, 1, color);
    }
  }
}
