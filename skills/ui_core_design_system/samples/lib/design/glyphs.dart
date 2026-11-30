import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The design's glyphs: code points of its own, with no font family, drawn
/// by [TendGlyph] as strokes in the design's ink. The app bundles no icon
/// font.
///
/// ```dart
/// TendIconButton(icon: TendGlyphs.add, semanticLabel: 'Add a plant', onPressed: () {})
/// ```
abstract final class TendGlyphs {
  /// A plus: add.
  static const IconData add = IconData(0xE001);

  /// A cross: close a sheet or a dialog.
  static const IconData close = IconData(0xE002);

  /// An arrow to the reading start: back. Mirrored right to left.
  static const IconData back = IconData(0xE003, matchTextDirection: true);

  /// A chevron to the reading start: the previous one. Mirrored right to
  /// left.
  static const IconData previous = IconData(0xE004, matchTextDirection: true);

  /// A chevron to the reading end: the next one. Mirrored right to left.
  static const IconData next = IconData(0xE005, matchTextDirection: true);

  /// An i in a ring: about.
  static const IconData info = IconData(0xE006);

  /// A cog: settings.
  static const IconData settings = IconData(0xE007);

  /// A chair: indoors.
  static const IconData indoors = IconData(0xE008);

  /// A tree: outdoors.
  static const IconData outdoors = IconData(0xE009);

  /// A drop: water.
  static const IconData water = IconData(0xE00A);

  /// Three dots in a row: more.
  static const IconData more = IconData(0xE00B);

  /// Two rules: a handle to drag by.
  static const IconData dragHandle = IconData(0xE00C);

  /// A heart: a favourite.
  static const IconData favourite = IconData(0xE00D);
}

/// One of [TendGlyphs], drawn by its code point at [size] in [color], as
/// `Icon` draws a font's glyph: the size and colour default to the nearest
/// `IconTheme`'s, and a glyph that matches the text direction is mirrored
/// right to left. A code point it does not know draws nothing.
class TendGlyph extends StatelessWidget {
  /// Draws [icon].
  const TendGlyph(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The glyph; null draws nothing at [size].
  final IconData? icon;

  /// Its square's side; null: the `IconTheme`'s, else 24.
  final double? size;

  /// Its ink; null: the `IconTheme`'s.
  final Color? color;

  /// What a screen reader calls it; null: it is not heard.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    var ink = color ?? theme.color ?? const Color(0xFF000000);
    final opacity = theme.opacity;
    if (color == null && opacity != null && opacity != 1) {
      ink = ink.withValues(alpha: ink.a * opacity);
    }
    Widget glyph = CustomPaint(
      size: Size.square(side),
      painter: _GlyphPainter(icon?.codePoint, ink),
    );
    if ((icon?.matchTextDirection ?? false) &&
        Directionality.of(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: glyph),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<IconData>('icon', icon))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// Each glyph on a 24 unit square, stroked 1.75 units wide with round ends.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.codePoint, this.color);

  final int? codePoint;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke);
    Path poly(List<Offset> points) => Path()..addPolygon(points, false);
    switch (codePoint) {
      case 0xE001: // add
        line(12, 5, 12, 19);
        line(5, 12, 19, 12);
      case 0xE002: // close
        line(6, 6, 18, 18);
        line(18, 6, 6, 18);
      case 0xE003: // back
        line(19, 12, 5, 12);
        canvas.drawPath(
          poly(const [Offset(11, 6), Offset(5, 12), Offset(11, 18)]),
          stroke,
        );
      case 0xE004: // previous
        canvas.drawPath(
          poly(const [Offset(14.5, 6), Offset(8.5, 12), Offset(14.5, 18)]),
          stroke,
        );
      case 0xE005: // next
        canvas.drawPath(
          poly(const [Offset(9.5, 6), Offset(15.5, 12), Offset(9.5, 18)]),
          stroke,
        );
      case 0xE006: // info
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        line(12, 11, 12, 16.5);
        canvas.drawCircle(const Offset(12, 7.75), 1.1, fill);
      case 0xE007: // settings
        canvas.drawCircle(const Offset(12, 12), 3, stroke);
        canvas.drawCircle(const Offset(12, 12), 6.5, stroke);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          line(
            12 + 6.5 * math.cos(a),
            12 + 6.5 * math.sin(a),
            12 + 9 * math.cos(a),
            12 + 9 * math.sin(a),
          );
        }
      case 0xE008: // indoors
        canvas.drawRRect(
          RRect.fromLTRBR(7, 5, 17, 12, const Radius.circular(2)),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(4, 11, 20, 16, const Radius.circular(2)),
          stroke,
        );
        line(6, 16, 6, 19);
        line(18, 16, 18, 19);
      case 0xE009: // outdoors
        canvas.drawPath(
          poly(const [Offset(12, 3.5), Offset(18.5, 15), Offset(5.5, 15)])
            ..close(),
          stroke,
        );
        line(12, 15, 12, 20.5);
      case 0xE00A: // water
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.5)
            ..cubicTo(15.5, 8, 18, 11, 18, 14.5)
            ..arcToPoint(
              const Offset(6, 14.5),
              radius: const Radius.circular(6),
            )
            ..cubicTo(6, 11, 8.5, 8, 12, 3.5)
            ..close(),
          stroke,
        );
      case 0xE00B: // more
        for (final x in const [6.0, 12.0, 18.0]) {
          canvas.drawCircle(Offset(x, 12), 1.6, fill);
        }
      case 0xE00C: // drag handle
        line(5, 9.5, 19, 9.5);
        line(5, 14.5, 19, 14.5);
      case 0xE00D: // favourite
        canvas.drawPath(
          Path()
            ..moveTo(12, 19.5)
            ..cubicTo(5, 14.5, 3.5, 11.5, 3.5, 8.75)
            ..arcToPoint(
              const Offset(12, 7),
              radius: const Radius.circular(4.4),
            )
            ..arcToPoint(
              const Offset(20.5, 8.75),
              radius: const Radius.circular(4.4),
            )
            ..cubicTo(20.5, 11.5, 19, 14.5, 12, 19.5)
            ..close(),
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.codePoint != codePoint || old.color != color;
}
