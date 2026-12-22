import 'package:flutter/widgets.dart';

/// Apple's checkmark for words of [size] points: a square 0.84 of the size, its line 0.089 of it, its corner 0.35 along. Drawn the same way
/// round in either reading direction.
class CheckMarkPainter extends CustomPainter {
  /// Draws it in [color].
  const CheckMarkPainter(this.color, this.size);

  /// Its colour.
  final Color color;

  /// The size of the words it stands beside.
  final double size;

  /// The side of the square it fills.
  double get side => .843 * size;

  @override
  void paint(Canvas canvas, Size box) {
    final t = .089 * size,
        square = Rect.fromCenter(
          center: box.center(Offset.zero),
          width: side,
          height: side,
        ),
        inner = square.deflate(t / 2);
    canvas.drawPath(
      Path()
        ..moveTo(inner.left, square.top + side * .511)
        ..lineTo(square.left + side * .349, inner.bottom)
        ..lineTo(inner.right, inner.top),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = t
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(CheckMarkPainter old) =>
      old.color != color || old.size != size;
}
