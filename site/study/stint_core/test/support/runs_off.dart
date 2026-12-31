import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawRulerPicker;

import 'screen.dart';

/// A letter or a digit: an icon is a glyph of its own.
final _words = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The room [o] leaves across for what stands in it: a clip's, a card's, a
/// page's; null for a box that only lays out.
Rect? _room(RenderObject o) => switch (o) {
  RenderClipRect() ||
  RenderClipRRect() ||
  RenderClipPath() ||
  RenderDecoratedBox() ||
  RenderPhysicalModel() ||
  RenderPhysicalShape() ||
  RenderAbstractViewport() => MatrixUtils.transformRect(
    o.getTransformTo(null),
    Offset.zero & (o as RenderBox).size,
  ),
  _ => null,
};

/// The texts that run past the room they stand in.
Set<String> runsOff(WidgetTester tester, double width) {
  final found = <String>{};
  // A ruler's scale runs on past both its ends.
  final rulers = tester.renderObjectList(find.byType(RawRulerPicker)).toSet();
  // What scrolls sideways may run on.
  final strips = tester
      .renderObjectList(
        find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView &&
              w.scrollDirection == Axis.horizontal,
        ),
      )
      .toSet();
  void read(RenderObject o, Rect room) {
    if (o is RenderOffstage && o.offstage) return;
    if (o is RenderOpacity && o.opacity == 0) return;
    if (o is RenderAnimatedOpacity && o.opacity.value == 0) return;
    if (o is RenderBox && (!o.hasSize || o.size.isEmpty)) return;
    if (o is RenderIndexedStack) {
      var shown = o.firstChild;
      for (var i = 0; i < (o.index ?? -1) && shown != null; i++) {
        shown = o.childAfter(shown);
      }
      if (shown != null) read(shown, room);
      return;
    }
    if (rulers.contains(o) || strips.contains(o)) return;
    if (o is RenderViewportBase && o.axis == Axis.horizontal) return;
    if (_room(o) case final own?) room = own;
    if (o is RenderParagraph) {
      final text = o.text.toPlainText(includeSemanticsLabels: false);
      // Word by word: the space a line ends with takes no room.
      final lines = [
        for (final word in RegExp(r'\S+').allMatches(text))
          ...o.getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          ),
      ];
      if (lines.isNotEmpty && _words.hasMatch(text)) {
        final ink = MatrixUtils.transformRect(
          o.getTransformTo(null),
          lines.map((l) => l.toRect()).reduce((a, b) => a.expandToInclude(b)),
        );
        String at(Rect r) => '${r.left.round()} to ${r.right.round()}';
        if ((ink.left < room.left - 1 || ink.right > room.right + 1) &&
            ink.right > 0 &&
            ink.left < width) {
          found.add('"$text" stands at ${at(ink)}, its room at ${at(room)}');
        }
      }
    }
    visitDrawn(o, (child) => read(child, room));
  }

  for (final view in tester.binding.renderViews) {
    read(view, Rect.fromLTWH(0, 0, width, double.infinity));
  }
  return found;
}
