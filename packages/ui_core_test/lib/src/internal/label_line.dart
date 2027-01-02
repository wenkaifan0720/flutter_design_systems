/// Finds where the capital letters of a one-line label are drawn, to centre
/// them. Internal; not exported.
///
/// ui_core_test has the same file. Change both together; a test compares them.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// The text field or the first text in [root] that isn't an icon; null if there
/// is none.
RenderBox? labelLine(RenderObject root) {
  RenderEditable? editable;
  RenderParagraph? paragraph;
  void visit(RenderObject node) {
    if (editable != null) return;
    if (node is RenderEditable && node.hasSize) {
      editable = node;
      return;
    }
    if (paragraph == null &&
        node is RenderParagraph &&
        node.hasSize &&
        !isIconGlyph(node.text.toPlainText(includeSemanticsLabels: false))) {
      paragraph = node;
    }
    node.visitChildren(visit);
  }

  visit(root);
  return editable ?? paragraph;
}

/// The text of [line].
String lineText(RenderBox line) => switch (line) {
  RenderParagraph(:final text) => text.toPlainText(
    includeSemanticsLabels: false,
  ),
  RenderEditable(:final text) =>
    text?.toPlainText(includeSemanticsLabels: false) ?? '',
  _ => '',
};

/// The boxes of [selection] in [line].
List<TextBox> lineBoxes(RenderBox line, TextSelection selection) =>
    switch (line) {
      final RenderParagraph p => p.getBoxesForSelection(selection),
      final RenderEditable e => e.getBoxesForSelection(selection),
      _ => const [],
    };

/// Whether [line] has widgets inside the text.
bool holdsWidgets(RenderBox line) =>
    line is RenderParagraph && line.childCount > 0;

/// Whether [line] is only one line high.
bool isOneLine(RenderBox line) {
  if (holdsWidgets(line)) return false;
  final height = switch (line) {
    final RenderParagraph p => p.getFullHeightForCaret(
      const TextPosition(offset: 0),
    ),
    // An editable that may wrap moves as lines come and go: not one line.
    final RenderEditable e => e.maxLines == 1 ? e.preferredLineHeight : 0.0,
    _ => 0.0,
  };
  return height > 0 && line.size.height < height * 1.5;
}

/// The height of the capital letters as a share of the font size, for a font
/// that isn't known.
const double typicalCapHeightFactor = 0.7;

/// The font size of the first text in [line], with the text scaling.
double labelFontSize(RenderBox line) => switch (line) {
  final RenderParagraph p => p.textScaler.scale(_fontSize(p.text) ?? 14),
  final RenderEditable e => e.textScaler.scale(
    (e.text == null ? null : _fontSize(e.text!)) ?? 14,
  ),
  _ => 14,
};

/// The top and the baseline of the capital letters in [line], or null if it has
/// widgets inside the text. [capHeightFactor] is their height as a share of the
/// font size. Without [laid], the baseline of its first line, the text is laid
/// out again to find it.
({double top, double baseline})? drawnCaps(
  RenderBox line,
  double capHeightFactor, {
  double? laid,
}) {
  final b = laid ?? laidBaseline(line);
  if (b == null) return null;
  final fontSize = labelFontSize(line);
  final baseline = (b + 0.5).floorToDouble();
  return (top: baseline - capHeightFactor * fontSize, baseline: baseline);
}

/// The style of the first text in [line], or null.
TextStyle? lineStyle(RenderBox line) {
  final span = switch (line) {
    RenderParagraph(:final text) => text,
    RenderEditable(:final text) => text,
    _ => null,
  };
  if (span == null) return null;
  TextStyle? found;
  bool visit(InlineSpan s, TextStyle? inherited) {
    final own = inherited == null ? s.style : inherited.merge(s.style);
    if (s is TextSpan) {
      if (s.text?.isNotEmpty ?? false) {
        found = own;
        return false;
      }
      for (final c in s.children ?? const <InlineSpan>[]) {
        if (!visit(c, own)) return false;
      }
    }
    return true;
  }

  visit(span, null);
  return found ?? span.style;
}

/// The first baseline of [line], measured from its top with the fonts that are
/// loaded now; null if it has widgets inside the text.
double? laidBaseline(RenderBox line) {
  if (holdsWidgets(line) || !line.hasSize) return null;
  final painter = freshPainter(line);
  if (painter == null) {
    return line.getDryBaseline(line.constraints, TextBaseline.alphabetic);
  }
  try {
    return painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  } finally {
    painter.dispose();
  }
}

/// Whether the text of [line] fits on one line, however tall its box is. False
/// for a text field.
bool laysOneLine(RenderBox line) {
  if (line is! RenderParagraph || holdsWidgets(line) || !line.hasSize) {
    return false;
  }
  final painter = freshPainter(line)!;
  try {
    return painter.computeLineMetrics().length == 1;
  } finally {
    painter.dispose();
  }
}

/// A new [TextPainter] with the text of [line], laid out in the same way. You
/// dispose it. Null if [line] isn't a text.
TextPainter? freshPainter(RenderBox line) {
  return switch (line) {
    final RenderParagraph p =>
      TextPainter(
        text: p.text,
        textAlign: p.textAlign,
        textDirection: p.textDirection,
        textScaler: p.textScaler,
        maxLines: p.maxLines,
        ellipsis: p.overflow == TextOverflow.ellipsis ? '\u2026' : null,
        locale: p.locale,
        strutStyle: p.strutStyle,
        textWidthBasis: p.textWidthBasis,
        textHeightBehavior: p.textHeightBehavior,
      )..layout(
        minWidth: p.constraints.minWidth,
        maxWidth: p.softWrap || p.overflow == TextOverflow.ellipsis
            ? p.constraints.maxWidth
            : double.infinity,
      ),
    // An editable lays out one line unbounded, more inside its width less
    // its caret's.
    RenderEditable(:final text?) && final e => switch (_widgetsIn(e, text)) {
      null => null,
      final widgets =>
        TextPainter(
            text: text,
            textAlign: e.textAlign,
            textDirection: e.textDirection,
            textScaler: e.textScaler,
            maxLines: e.maxLines == 1 ? 1 : null,
            locale: e.locale,
            strutStyle: e.strutStyle,
            textWidthBasis: e.textWidthBasis,
            textHeightBehavior: e.textHeightBehavior,
          )
          ..setPlaceholderDimensions(widgets)
          ..layout(
            maxWidth: e.maxLines == 1
                ? double.infinity
                : math.max(0.0, e.constraints.maxWidth - e.cursorWidth - 1),
          ),
    },
    _ => null,
  };
}

// The boxes of the widgets among [text] in [line] (words suggested after what
// is typed, say), as it has laid them out: none without one, and null while it
// has yet to lay them out.
List<PlaceholderDimensions>? _widgetsIn(RenderEditable line, InlineSpan text) {
  final spans = <PlaceholderSpan>[];
  text.visitChildren((span) {
    if (span is PlaceholderSpan) spans.add(span);
    return true;
  });
  if (spans.length != line.childCount) return null;
  final found = <PlaceholderDimensions>[];
  var child = line.firstChild;
  for (final span in spans) {
    if (child == null || !child.hasSize) return null;
    found.add(
      PlaceholderDimensions(
        size: child.size,
        alignment: span.alignment,
        baseline: span.baseline,
        baselineOffset: span.alignment == PlaceholderAlignment.baseline
            ? child.getDryBaseline(child.constraints, span.baseline!)
            : null,
      ),
    );
    child = line.childAfter(child);
  }
  return found;
}

// The font size the first words of [span] are set in, unscaled (an empty
// span's own style's); null when no style gives one (the engine's default,
// 14, then applies).
double? _fontSize(InlineSpan span) {
  double? found;
  bool visit(InlineSpan s, double? inherited) {
    final own = s.style?.fontSize ?? inherited;
    if (s is TextSpan) {
      if (s.text?.isNotEmpty ?? false) {
        found = own;
        return false;
      }
      for (final c in s.children ?? const <InlineSpan>[]) {
        if (!visit(c, own)) return false;
      }
    }
    return true;
  }

  visit(span, null);
  return found ?? span.style?.fontSize;
}

/// Whether [text] is a character of an icon font.
bool isIconGlyph(String text) {
  final runes = text.runes.toList();
  if (runes.length != 1) return false;
  final r = runes.single;
  return (r >= 0xE000 && r <= 0xF8FF) || r >= 0xF0000;
}
