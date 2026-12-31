import 'package:flutter/painting.dart';

import '../grid/canvas.dart';

// Tells the parts of a meter, the slices of a donut and the bars of a chart
// apart where a palette gives several of them one ink. Not exported.

// How dense the parts after the first of one ink are drawn, in turn; 0: in
// lines, a row on and a row off.
const List<int> _levels = [16, 8, 4, 12, 0];

/// Whether [a] and [b] are the same, or so near that they read as one.
bool pixelInksAlike(Color a, Color b) =>
    (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs() < 0.24;

/// How dense each of [inks] is drawn: whole, but of several that are alike only
/// the first.
List<int> pixelPartLevels(List<Color> inks) => [
  for (final (i, ink) in inks.indexed)
    _levels[inks.take(i).where((other) => pixelInksAlike(ink, other)).length %
        _levels.length],
];

/// Draws [ink] at [level] in the box at [x], [y].
void pixelPartInk(
  PixelCanvas canvas,
  int x,
  int y,
  int w,
  int h,
  Color ink,
  int level,
) {
  if (level > 0) return canvas.dither(x, y, w, h, ink, level);
  for (var row = 0; row < h; row += 2) {
    canvas.rect(x, y + row, w, 1, ink);
  }
}

/// Whether the pixel at [x], [y] has the ink at [level].
bool pixelPartInked(int x, int y, int level) =>
    level > 0 ? pixelBayer4[y & 3][x & 3] < level : y.isEven;
