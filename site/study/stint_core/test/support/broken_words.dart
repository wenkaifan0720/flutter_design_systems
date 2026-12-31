import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screen.dart';

/// What a line may not end inside: letters with their marks and digits, an
/// apostrophe between two letters, a point, comma or colon between two
/// digits. (Chinese ends a line between any two characters.)
final _whole = RegExp(
  r"(?:(?!\p{Script=Han})[\p{L}\p{M}\p{N}])+(?:(?:(?<=\p{L})['’](?=\p{L})|(?<=\p{N})[.,:٫٬](?=\p{N}))(?:(?!\p{Script=Han})[\p{L}\p{M}\p{N}])+)*",
  unicode: true,
);
final _arabic = RegExp(r'\p{Script=Arabic}', unicode: true);

/// The words [box] breaks over two lines.
Iterable<String> _broken(RenderBox box) sync* {
  final (text, boxesOf) = switch (box) {
    RenderParagraph() => (
      box.text.toPlainText(includeSemanticsLabels: false),
      (TextSelection s) =>
          box.getBoxesForSelection(s, boxHeightStyle: ui.BoxHeightStyle.max),
    ),
    RenderEditable() => (box.plainText, box.getBoxesForSelection),
    _ => ('', (TextSelection _) => const <ui.TextBox>[]),
  };
  for (final word in _whole.allMatches(text)) {
    final boxes = boxesOf(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    if (boxes.length < 2) continue;
    final tops = boxes.map((b) => b.top).toList()..sort();
    if (tops.last - tops.first < (boxes.first.bottom - boxes.first.top) / 2) {
      continue;
    }
    if (_arabic.hasMatch(word[0]!) && _standIn(word, boxesOf)) continue;
    yield word[0]!;
  }
}

/// Whether the test's own face stands in for the Arabic a browser fetches,
/// each letter a square: the word is far wider than anywhere else.
bool _standIn(Match word, List<ui.TextBox> Function(TextSelection) boxesOf) {
  final widths = {
    for (var i = word.start; i < word.end; i++)
      for (final b in boxesOf(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      ))
        (b.right - b.left).round(),
  };
  return widths.length == 1;
}

/// The words shown broken, each with the text it stands in.
Set<String> brokenWords(WidgetTester tester) {
  final found = <String>{};
  void read(RenderObject o) {
    if (o is RenderOffstage && o.offstage) return;
    if (o is RenderOpacity && o.opacity == 0) return;
    if (o is RenderAnimatedOpacity && o.opacity.value == 0) return;
    if (o is RenderBox && (!o.hasSize || o.size.isEmpty)) return;
    if (o is RenderIndexedStack) {
      var shown = o.firstChild;
      for (var i = 0; i < (o.index ?? -1) && shown != null; i++) {
        shown = o.childAfter(shown);
      }
      if (shown != null) read(shown);
      return;
    }
    if (o is RenderBox) {
      for (final word in _broken(o)) {
        final text = o is RenderParagraph
            ? o.text.toPlainText(includeSemanticsLabels: false)
            : (o as RenderEditable).plainText;
        found.add(word == text ? '"$word"' : '"$word" in "$text"');
      }
    }
    visitDrawn(o, read);
  }

  tester.binding.renderViews.forEach(read);
  return found;
}
