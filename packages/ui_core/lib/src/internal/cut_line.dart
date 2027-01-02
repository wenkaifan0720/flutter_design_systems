/// Paints text that is cut off without losing the bottom of its letters.
/// Internal; not exported.
library;

import 'package:flutter/rendering.dart';

import 'label_line.dart';

/// Paints [child] at [offset]. If it is a text that is cut off, the bottom of
/// letters such as g and the accents of capital letters stay whole.
void paintWholeLetters(
  PaintingContext context,
  RenderBox child,
  Offset offset,
) {
  final line = onlyParagraph(child);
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

/// The paragraph that [box] is, or holds inside what only describes it (the
/// semantics label of a text, its mouse cursor).
RenderParagraph? onlyParagraph(RenderBox box) {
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
