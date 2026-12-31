import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'words_on.dart';

// Where a line may end: at a space, after a hyphen or a stroke.
final _piece = RegExp(r'[^\s\-–—/·…]+');

// How far [words] run past the end of what they are drawn in, without dots: their
// own line, or what cuts off what is in it. A list one pulls along cuts nothing.
double _cut(RenderParagraph words) {
  final one = words.maxLines == 1 || !words.softWrap;
  final wide = words.getMaxIntrinsicWidth(double.infinity);
  if (one &&
      words.overflow != TextOverflow.ellipsis &&
      wide > words.size.width) {
    return wide - words.size.width;
  }
  final box = MatrixUtils.transformRect(
    words.getTransformTo(null),
    Offset.zero & words.size,
  );
  RenderObject child = words;
  for (
    var parent = words.parent;
    parent != null && parent is! RenderAbstractViewport;
    child = parent, parent = parent.parent
  ) {
    final clip = parent.describeApproximatePaintClip(child);
    if (clip == null) continue;
    final seen = MatrixUtils.transformRect(parent.getTransformTo(null), clip);
    if (!seen.overlaps(box)) return 0;
    if (box.right > seen.right + 1) return box.right - seen.right;
    if (box.left < seen.left - 1) return seen.left - box.left;
  }
  return 0;
}

/// What is wrong with the lines on the page now: one that ends inside a word, words
/// that are cut off, and a name in its head that is cut short.
///
/// On a phone every word in the head counts; on a wider page only its name, since a
/// list beside it may shorten what it holds.
Iterable<String> lineFaults(WidgetTester tester, {required bool phone}) sync* {
  final seen = <RenderObject>{};
  for (final MapEntry(key: said, value: things) in wordsOn(
    tester,
    all: true,
  ).entries) {
    for (final (place, element, list) in things) {
      final words = element.renderObject;
      if (words is! RenderParagraph || !seen.add(words)) continue;
      final text = words.text.toPlainText();
      for (final word in _piece.allMatches(text)) {
        final boxes = words.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        // A count in smaller figures stands on the same line.
        if (boxes.any((box) => box.top > boxes.first.bottom - 2)) {
          yield 'a line ends inside "${word[0]}" of "$said"';
        }
      }
      // The page under a sheet or another page may stand a little aside.
      final inSight = tester
          .hitTestOnBinding(place.center)
          .path
          .any((entry) => entry.target == words);
      if (_cut(words) case final by when by > 1 && inSight) {
        yield '"$said" is cut off by ${by.toStringAsFixed(1)}';
      }
      if (list == null &&
          place.top < 160 &&
          (phone || (words.text.style?.fontSize ?? 0) >= 17) &&
          words.didExceedMaxLines) {
        yield '"$said" is cut short in the head';
      }
    }
  }
}

bool _scrolls(RenderObject child) {
  for (var parent = child.parent; parent != null; parent = parent.parent) {
    if (parent is RenderAbstractViewport) return true;
  }
  return false;
}

/// What is wrong with the [names] of the places at the foot of a page [height] high:
/// they make more than one row, or are written in more than one size.
///
/// One that is pressed in stands a little lower and still in its row: the next row
/// begins where the middles are more than half a line apart.
Iterable<String> footFaults(
  WidgetTester tester,
  List<String> names,
  double height,
) sync* {
  final all = {for (final name in names) name.toLowerCase()};
  final places = <Rect>[], sizes = <double, String>{};
  for (final words in tester.allRenderObjects.whereType<RenderParagraph>()) {
    if (!words.attached || !words.hasSize) continue;
    final said = words.text.toPlainText();
    if (!all.contains(said.toLowerCase())) continue;
    // In a list it is a heading of the page.
    if (_scrolls(words)) continue;
    // A name may be shrunk to fit.
    final at = MatrixUtils.transformRect(
      words.getTransformTo(null),
      Offset.zero & words.size,
    );
    if (at.top <= height - 120) continue;
    places.add(at);
    final size =
        words.textScaler.scale(words.text.style?.fontSize ?? 14) *
        at.height /
        words.size.height;
    if (!sizes.keys.any((other) => (other - size).abs() < .1)) {
      sizes[size] = said;
    }
  }
  places.sort((a, b) => a.center.dy.compareTo(b.center.dy));
  var rows = 0;
  double? row;
  for (final place in places) {
    if (row != null && place.center.dy - row <= place.height / 2) continue;
    row = place.center.dy;
    rows++;
  }
  if (rows > 1) yield 'the places stand in $rows rows';
  if (sizes.length > 1) {
    final each = [
      for (final MapEntry(key: size, value: said) in sizes.entries)
        '"$said" ${size.toStringAsFixed(1)}',
    ];
    yield 'the names of a bar have ${sizes.length} sizes: ${each.join(', ')}';
  }
}
