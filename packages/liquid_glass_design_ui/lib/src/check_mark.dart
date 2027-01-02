import 'package:flutter/widgets.dart';

/// Apple's checkmark for words of [size] points: a square 0.84 of the size, its line [weight] of it, its corner 0.35 along. Drawn the same
/// way round in either reading direction.
class CheckMarkPainter extends CustomPainter {
  /// Draws it in [color].
  const CheckMarkPainter(this.color, this.size) : weight = .089, mixed = false;

  /// A menu's, which is bolder, or the line of a [mixed] row in its place.
  const CheckMarkPainter.bold(this.color, this.size, {this.mixed = false})
    : weight = .145;

  /// Its colour.
  final Color color;

  /// The size of the words it stands beside.
  final double size;

  /// How thick its line is, of [size].
  final double weight;

  /// Whether it is a line, as thick as the check and nearly as wide (9.7 of 10.3 points on an iPhone), through the middle.
  final bool mixed;

  /// The side of the square it fills.
  double get side => .843 * size;

  @override
  void paint(Canvas canvas, Size box) {
    final t = weight * size,
        square = Rect.fromCenter(
          center: box.center(Offset.zero),
          width: side,
          height: side,
        ),
        inner = square.deflate(t / 2);
    final reach = (side * .94 - t) / 2;
    canvas.drawPath(
      mixed
          ? (Path()
              ..moveTo(square.center.dx - reach, square.center.dy)
              ..lineTo(square.center.dx + reach, square.center.dy))
          : (Path()
              ..moveTo(inner.left, square.top + side * .511)
              ..lineTo(square.left + side * .349, inner.bottom)
              ..lineTo(inner.right, inner.top)),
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
      old.color != color ||
      old.size != size ||
      old.weight != weight ||
      old.mixed != mixed;
}
