// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's glyphs, drawn with a pen: Ink ships no icon font. [notes] is a role
/// of Ink's own; the lens answers the shared [RawGlyph.search], so a part
/// that asks Ink's glyphs for search draws it too.
abstract final class InkGlyphs {
  static const notes = RawGlyph('ink.notes');

  static const glyphs = RawGlyphs({notes: _notes, RawGlyph.search: _lens});

  static Widget _notes(BuildContext context) => const InkPen(InkStroke.lines);
  static Widget _lens(BuildContext context) => const InkPen(InkStroke.lens);
}

const inkDestinations = [
  RawNavigationDestination(label: 'Notes', icon: InkGlyph(InkGlyphs.notes)),
  RawNavigationDestination(label: 'Search', icon: InkGlyph(RawGlyph.search)),
];

/// One of Ink's glyphs, by role, in the [IconTheme]'s size and colour.
class InkGlyph extends StatelessWidget {
  const InkGlyph(this.glyph, {super.key});

  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) => InkGlyphs.glyphs.build(context, glyph);
}

/// What Ink's pen draws.
enum InkStroke { lines, lens }

/// A pen drawing in the [IconTheme]'s size and colour.
class InkPen extends StatelessWidget {
  const InkPen(this.stroke, {super.key});

  final InkStroke stroke;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final side = icon.size ?? 24;
    return CustomPaint(
      size: Size.square(side),
      painter: _PenPainter(
        stroke,
        icon.color ?? const Color(0xFF000000),
        side / 24,
      ),
    );
  }
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.stroke, this.color, this.scale);

  final InkStroke stroke;
  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    switch (stroke) {
      case InkStroke.lines: // Three ruled lines.
        for (final y in [7.0, 12.0, 17.0]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), pen);
        }
      case InkStroke.lens: // A lens and its handle.
        canvas
          ..drawCircle(const Offset(10, 10), 5, pen)
          ..drawLine(const Offset(14, 14), const Offset(19, 19), pen);
    }
  }

  @override
  bool shouldRepaint(_PenPainter oldDelegate) =>
      oldDelegate.stroke != stroke ||
      oldDelegate.color != color ||
      oldDelegate.scale != scale;
}
