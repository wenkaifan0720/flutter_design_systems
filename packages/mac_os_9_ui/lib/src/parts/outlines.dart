import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';

import '../grid/grid.dart';

/// The outlines of windows over everything else: while one is dragged, while its
/// size changes, and as it opens. Every second pixel of a line has the opposite
/// colour of what is behind it, so that it shows on everything.
class MacOs9Outlines extends StatelessWidget {
  /// A band of 2 pixels for each of [windows], round the window and its shadow.
  const MacOs9Outlines.bands(this.windows, {super.key, required this.grid})
    : lines = null;

  /// Lines of 1 pixel round one window and its content, which begins [title]
  /// pixels from the top.
  const MacOs9Outlines.lines(
    Rect window, {
    super.key,
    required this.grid,
    required int title,
  }) : windows = const [],
       lines = (window, title);

  /// The places of the windows with their shadows, in the overlay.
  final List<Rect> windows;

  /// The window whose size changes, and the height of its title.
  final (Rect, int)? lines;

  /// The grid of the window.
  final MacOs9Grid grid;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _OutlinePainter(
          windows,
          lines,
          grid,
          Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    ),
  );
}

class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.windows, this.lines, this.grid, this.isRtl);

  final List<Rect> windows;
  final (Rect, int)? lines;
  final MacOs9Grid grid;

  // Whether the shadow is on the left.
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    for (final window in windows) {
      _draw(canvas, window, (area, w, h) {
        area(0, 0, w, 2);
        area(0, 2, 2, h - 2);
        area(w - 1, 2, 2, h - 3);
        area(2, h - 1, w - 1, 2);
        area(w - 2, 2, 1, 2);
        area(2, h - 2, 2, 1);
      }, odd: true);
    }
    if (lines case (final window, final title)) {
      _draw(canvas, window, (area, w, h) {
        void box(int x, int y, int w, int h) {
          area(x, y, w, 1);
          area(x, y + h - 1, w, 1);
          area(x, y + 1, 1, h - 2);
          area(x + w - 1, y + 1, 1, h - 2);
        }

        box(0, 0, w, h);
        if (h > title + 6) box(5, title - 1, w - 10, h - title - 4);
      }, odd: false);
    }
  }

  // Turns every second pixel in the areas of [window] to its opposite. [areas]
  // gets the size of the window without its shadow.
  void _draw(
    Canvas canvas,
    Rect window,
    void Function(void Function(int x, int y, int w, int h) area, int w, int h)
    areas, {
    required bool odd,
  }) {
    final u = grid.unit;
    final wide = grid.round(window.width), high = grid.round(window.height);
    if (wide < 8 || high < 8) return;
    final left = grid.round(window.left) * u, top = grid.round(window.top) * u;
    final points = <double>[];
    areas(
      (x, y, w, h) {
        for (var j = y; j < y + h; j++) {
          for (var i = x + ((x + j).isOdd == odd ? 0 : 1); i < x + w; i += 2) {
            final column = isRtl ? wide - 1 - i : i;
            points
              ..add(left + (column + .5) * u)
              ..add(top + (j + .5) * u);
          }
        }
      },
      wide - 1,
      high - 1,
    );
    canvas.drawRawPoints(
      PointMode.points,
      Float32List.fromList(points),
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..blendMode = BlendMode.difference
        ..strokeCap = StrokeCap.square
        ..strokeWidth = u
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter oldDelegate) =>
      oldDelegate.windows != windows ||
      oldDelegate.lines != lines ||
      oldDelegate.grid != grid ||
      oldDelegate.isRtl != isRtl;
}
