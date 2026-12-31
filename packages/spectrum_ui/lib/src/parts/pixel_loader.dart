import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

part 'pixel_pictures.dart';

/// A small moving picture of squares that shows that something is running, such
/// as an answer that is being written.
///
/// ```dart
/// const SpectrumPixelLoader(picture: SpectrumPixelPicture.pencil)
/// ```
///
/// {@category Feedback}
class SpectrumPixelLoader extends StatelessWidget {
  /// The picture [picture].
  const SpectrumPixelLoader({
    super.key,
    this.picture = SpectrumPixelPicture.comment,
    this.isPlaying = true,
    this.size = 21,
    this.semanticLabel,
    this.style,
  });

  /// The picture.
  final SpectrumPixelPicture picture;

  /// Whether it moves. It never does when the user asked for less motion.
  final bool isPlaying;

  /// The width and height; a multiple of 7 is the sharpest.
  final double size;

  /// The name for a screen reader; null when a text beside it says the same.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.pixelLoaderStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the squares.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).pixelLoaderStyle,
    ], const {});
    final moves = isPlaying && !rawReduceMotionOf(context);
    final squares = _squaresOf(picture);
    // The last square sets off, falls, stays and goes.
    final length = math.max(1, squares.last.late) + _fall + _stay + _leave;
    final drawn = RepaintBoundary(
      child: RawLoopBuilder(
        time: Duration(microseconds: (length / _frames * 1e6).round()),
        running: moves && SpectrumSight.of(context),
        builder: (context, turn, _) => CustomPaint(
          size: Size.square(size),
          painter: _PixelPainter(
            squares: squares,
            length: length,
            clock: moves ? turn : null,
            color: part.ink(IconTheme.of(context).color ?? part.colors.body),
          ),
        ),
      ),
    );
    final name = semanticLabel;
    return name == null ? drawn : Semantics(label: name, child: drawn);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isPlaying', value: isPlaying, ifTrue: 'isPlaying'))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The pictures move by frames of a thirtieth of a second.
const double _frames = 30;

class _Square {
  const _Square(this.column, this.row, this.late);

  final int column, row;
  // How many frames after the first one it sets off.
  final double late;
}

List<_Square> _squaresOf(SpectrumPixelPicture picture) {
  final all = <(int, int)>[
    for (var i = 0; i < picture._squares.length; i += 2)
      (
        picture._squares.codeUnitAt(i) - 48,
        picture._squares.codeUnitAt(i + 1) - 48,
      ),
  ];
  // They come row by row from the foot, one after the other in a row.
  final squares = <_Square>[];
  var start = 0;
  var inRow = 0;
  for (final (i, (column, row)) in all.indexed) {
    if (i > 0 && row != all[i - 1].$2) {
      start += math.max(0, inRow - 1) * picture._step;
      inRow = 0;
    }
    squares.add(_Square(column, row, (start + inRow * picture._step) * 1.0));
    inRow++;
  }
  return squares;
}

// In frames: a square falls and settles, stays, and falls out.
const double _fall = 13, _stay = 42, _leave = 12;

class _PixelPainter extends CustomPainter {
  _PixelPainter({
    required this.squares,
    required this.length,
    required this.clock,
    required this.color,
  });

  final List<_Square> squares;
  final double length;
  final double? clock;
  final Color color;

  // How far over or under its place a square is, and how large.
  static (double, double) _at(double frame, double late) {
    final leaves = late + _fall + _stay;
    final from = late + 4, whole = late + 8.5;
    final down = frame < late
        ? -26.0
        : frame < late + 10
        ? -26 +
              27 *
                  const Cubic(0.333, 0, 0.667, 1).transform((frame - late) / 10)
        : frame < late + _fall
        ? 1 - const Cubic(0.333, 0, 0.833, 1).transform((frame - late - 10) / 3)
        : frame < leaves
        ? 0.0
        : frame < leaves + _leave
        ? 26 *
              const Cubic(
                0.563,
                0,
                0.906,
                0.757,
              ).transform((frame - leaves) / _leave)
        : 26.0;
    final large = frame < from
        ? 0.1 * frame / from
        : frame < whole
        ? 0.1 +
              0.9 *
                  const Cubic(
                    0.505,
                    0.015,
                    0.42,
                    0.938,
                  ).transform((frame - from) / (whole - from))
        : frame < leaves
        ? 1.0
        : frame < leaves + 6.9
        ? 1 -
              0.7 *
                  const Cubic(
                    0.538,
                    0.017,
                    0.851,
                    0.357,
                  ).transform((frame - leaves) / 6.9)
        : math.max(0.0, 0.3 * (1 - (frame - leaves - 6.9) / (_leave - 6.9)));
    return (down, large);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final each = size.width / 7;
    final now = clock;
    final frame = now == null ? null : now * length;
    // The whole picture comes and goes softly.
    final shown = frame == null
        ? 1.0
        : math.min(1.0, math.min(frame, length - frame) / _leave);
    if (shown <= 0) return;
    final places = {for (final s in squares) s.column * 8 + s.row};
    bool has(int column, int row) =>
        column >= 0 && row >= 0 && places.contains(column * 8 + row);
    final path = Path();
    for (final s in squares) {
      final (down, large) = frame == null ? (0.0, 1.0) : _at(frame, s.late);
      if (large <= 0) continue;
      final x = s.column, y = s.row;
      // Only the picture's own corners are round.
      Radius corner(int dx, int dy) =>
          has(x + dx, y) || has(x, y + dy) || has(x + dx, y + dy)
          ? Radius.zero
          : const Radius.circular(1);
      final rect = Rect.fromCenter(
        center: Offset((x + 0.5) * each, (y + 0.5) * each + down),
        width: each * large,
        height: each * large,
      );
      path.addRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: corner(-1, -1),
          topRight: corner(1, -1),
          bottomLeft: corner(-1, 1),
          bottomRight: corner(1, 1),
        ),
      );
    }
    canvas.drawPath(
      path,
      Paint()..color = color.withValues(alpha: color.a * shown),
    );
  }

  @override
  bool shouldRepaint(_PixelPainter old) =>
      old.squares != squares || old.clock != clock || old.color != color;
}
