/// How a paragraph cut short is painted with whole letters. Internal; not
/// exported.
library;

import 'package:flutter/rendering.dart';

import 'label_line.dart';

/// Paints [child] at [offset]; where it is a paragraph cut short, without the
/// clip that takes the feet and the accents of its letters.
///
/// A paragraph with more words than room clips itself to its box, and a line
/// set lower than its font's letters is a box lower than they are. The words
/// are laid out again as the paragraph lays them out and painted where it
/// paints them, so nothing but the missing part of the letters changes.
void paintWholeLetters(
  PaintingContext context,
  RenderBox child,
  Offset offset,
) {
  final line = _paragraph(child);
  final words = line == null ? null : _cutWords(line);
  if (line == null || words == null) {
    context.paintChild(child, offset);
    return;
  }
  // The paragraph is still painted, into nothing: one that is passed over
  // stays marked as in need of paint, and a later change of its color alone
  // would not reach the screen.
  context.canvas
    ..save()
    ..clipRect(Rect.zero);
  context.paintChild(child, offset);
  context.canvas.restore();
  // Whole above and below; at the sides a word may be cut, and stays cut.
  final reach = labelFontSize(line);
  context.canvas
    ..save()
    ..clipRect(
      Rect.fromLTRB(
        offset.dx,
        offset.dy - reach,
        offset.dx + line.size.width,
        offset.dy + line.size.height + reach,
      ),
    );
  words.paint(context.canvas, offset);
  context.canvas.restore();
  words.dispose();
}

// The paragraph [box] is, or holds inside what only describes it (a [Text]'s
// semantics label, its mouse cursor).
RenderParagraph? _paragraph(RenderBox box) {
  RenderBox? at = box;
  while (at is RenderSemanticsAnnotations ||
      at is RenderExcludeSemantics ||
      at is RenderMouseRegion) {
    at = (at! as RenderProxyBox).child;
  }
  return at is RenderParagraph ? at : null;
}

// [line]'s words as it lays them out, where it cuts them; null where it shows
// them all, and where Flutter's own drawing is kept.
TextPainter? _cutWords(RenderParagraph line) {
  if (line.registrar != null || holdsWidgets(line)) return null;
  if (line.overflow != TextOverflow.clip &&
      line.overflow != TextOverflow.ellipsis) {
    return null;
  }
  final laid = line.textSize;
  final cut = line.didExceedMaxLines || laid.width > line.size.width;
  // A box lower than its lines hides whole lines, not the feet of letters.
  if (!cut || laid.height > line.size.height) return null;
  return freshPainter(line);
}
