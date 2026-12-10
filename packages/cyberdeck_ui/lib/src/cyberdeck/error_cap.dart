import 'package:flutter/widgets.dart';

import 'cut.dart';
import 'theme.dart';

/// How wide the hatched "!" tab is that a field in error carries at its end.
const double cyberdeckErrorCapWidth = 26;

/// The hatched "!" tab a field in error carries at its end edge, clipped to
/// the field's [border]: a child of the field's [Stack], over the field's
/// face. The field leaves [cyberdeckErrorCapWidth] free at its end for it.
Widget cyberdeckErrorCap(BuildContext context, ShapeBorder border) {
  final c = CyberdeckTheme.of(context).colors;
  final dir = Directionality.of(context);
  return Positioned.fill(
    child: ClipPath(
      clipper: ShapeBorderClipper(shape: border, textDirection: dir),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: SizedBox(
          width: cyberdeckErrorCapWidth,
          height: double.infinity,
          child: CustomPaint(
            painter: _ErrorCapPainter(
              fill: c.danger,
              mark: c.onDanger,
              direction: dir,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ErrorCapPainter extends CustomPainter {
  const _ErrorCapPainter({
    required this.fill,
    required this.mark,
    required this.direction,
  });

  final Color fill;
  final Color mark;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    // Solid danger cap
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    // Crisp 4px inner vertical hazard seam
    final seamX = rtl ? size.width - 4 : 0.0;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(seamX, 0, 4, size.height));
    final seamPaint = Paint()..color = mark.withValues(alpha: 0.35);
    for (var y = -6.0; y < size.height + 6; y += 6) {
      canvas.drawPath(
        Path()
          ..moveTo(seamX, y + 3)
          ..lineTo(seamX + 4, y)
          ..lineTo(seamX + 4, y + 3)
          ..lineTo(seamX, y + 6)
          ..close(),
        seamPaint,
      );
    }
    canvas.restore();
    // Bold geometric exclamation mark (colorblind-safe alert glyph)
    final cx = rtl ? (size.width - 4) / 2 : 4 + (size.width - 4) / 2;
    final cy = size.height / 2;
    final markPaint = Paint()..color = mark;
    canvas.drawRect(Rect.fromLTWH(cx - 1.25, cy - 7, 2.5, 9), markPaint);
    paintCyberdeckDiamond(canvas, Offset(cx, cy + 5.5), 2.0, markPaint);
  }

  @override
  bool shouldRepaint(_ErrorCapPainter old) =>
      old.fill != fill || old.mark != mark || old.direction != direction;
}
