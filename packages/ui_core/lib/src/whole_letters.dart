/// A label cut short with its last line's letters drawn whole.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'cap_center.dart' show RawCapCenter;
import 'internal/cut_line.dart';

/// Draws a label that is cut short with whole letters: the feet of a g, a p or
/// a y, and the accents of its capitals.
///
/// Flutter clips a text that has more words than room to the text's own box,
/// and that box is as high as its lines. A label whose style sets a line lower
/// than its font's letters, as controls do, so loses their feet the moment it
/// ends in an ellipsis. Around such a [Text] this widget draws the same words
/// at the same place and leaves out that clip above and below them.
///
/// Nothing moves: the label keeps its size, and one that fits is drawn as it
/// was. What it paints of a cut one may reach a few pixels past its box, as a
/// label that fits does.
///
/// Wrap the [Text] itself. A label in a [RawCapCenter] needs no more than that:
/// it is drawn whole there. A text that can be selected (one under a
/// `SelectionArea`), one that fades out and one with widgets inside are drawn
/// as Flutter draws them.
///
/// ```dart
/// RawWholeLetters(
///   child: Text(
///     'Paying by the end of July',
///     maxLines: 1,
///     overflow: TextOverflow.ellipsis,
///     style: TextStyle(fontSize: 14, height: 1),
///   ),
/// )
/// ```
///
/// {@category Styles & themes}
class RawWholeLetters extends SingleChildRenderObjectWidget {
  /// Draws [child], a [Text], with whole letters where it is cut short.
  const RawWholeLetters({super.key, required Widget super.child});

  @override
  RenderWholeLetters createRenderObject(BuildContext context) =>
      RenderWholeLetters();
}

/// Draws its child, a paragraph, with whole letters where it is cut short
/// ([RawWholeLetters]).
///
/// {@category Styles & themes}
class RenderWholeLetters extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) paintWholeLetters(context, child, offset);
  }
}
