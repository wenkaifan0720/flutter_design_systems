// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's own glyphs, named by code points of its own. Ink ships no icon
/// font, so they take no fontFamily: each is a name a destination carries,
/// which Ink's destinationBuilder draws, never an Icon.
abstract final class InkGlyphs {
  static const notes = IconData(0xE001);
  static const search = IconData(0xE002);
}

const inkDestinations = [
  RawNavigationDestination(label: 'Notes', icon: InkGlyphs.notes),
  RawNavigationDestination(label: 'Search', icon: InkGlyphs.search),
];

/// Draws one of [InkGlyphs] by its code point: a destinationBuilder builds
/// `InkGlyph(destination.icon, color: ...)`.
class InkGlyph extends StatelessWidget {
  const InkGlyph(this.icon, {super.key, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: _GlyphPainter(icon.codePoint, color),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.codePoint, this.color);

  final int codePoint;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    switch (codePoint) {
      case 0xE001: // Three ruled lines.
        for (final y in [7.0, 12.0, 17.0]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), pen);
        }
      case 0xE002: // A lens and its handle.
        canvas
          ..drawCircle(const Offset(10, 10), 5, pen)
          ..drawLine(const Offset(14, 14), const Offset(19, 19), pen);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.codePoint != codePoint || oldDelegate.color != color;
}
