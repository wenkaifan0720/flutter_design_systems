import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/grid.dart';

/// What a title bar is made of.
enum MacOs9TitleSlot {
  /// What is before the lines, such as a button.
  leading,

  /// The lines before the title.
  start,

  /// The picture before the title.
  icon,

  /// The title.
  title,

  /// The lines after the title.
  end,

  /// What is after the lines.
  trailing,
}

/// The title in the middle of its bar, as far as the rest leaves room, and the
/// lines on both sides of it.
class MacOs9TitleLayout extends MultiChildLayoutDelegate {
  /// A layout in whole pixels of [grid].
  MacOs9TitleLayout({
    required this.grid,
    required this.textDirection,
    required this.start,
    required this.end,
    this.margin = 5,
    this.gap = (3, 2),
    this.icon = 0,
  });

  /// The grid.
  final MacOs9Grid grid;

  /// The text direction.
  final TextDirection textDirection;

  /// Where the lines begin and end, from the sides. What is before and after them
  /// stands there instead, if there is something.
  final int start, end;

  /// Between the lines and what is before or after them.
  final int margin;

  /// Between the lines and the title, before and after it.
  final (int, int) gap;

  /// The size of the picture, or 0.
  final int icon;

  @override
  void performLayout(Size size) {
    final width = grid.round(size.width), height = grid.round(size.height);
    void place(MacOs9TitleSlot slot, int x, int y, int w) => positionChild(
      slot,
      Offset(
        grid.size(textDirection == TextDirection.rtl ? width - x - w : x),
        grid.size(y),
      ),
    );
    (int, int) measure(MacOs9TitleSlot slot, int room) {
      final size = layoutChild(
        slot,
        BoxConstraints(maxWidth: grid.size(math.max(0, room))),
      );
      return (grid.ceil(size.width), grid.round(size.height));
    }

    var first = start, last = width - end;
    if (hasChild(MacOs9TitleSlot.leading)) {
      final (w, h) = measure(MacOs9TitleSlot.leading, last - first);
      place(MacOs9TitleSlot.leading, first, (height - h) ~/ 2, w);
      if (w > 0) first += w + margin;
    }
    if (hasChild(MacOs9TitleSlot.trailing)) {
      final (w, h) = measure(MacOs9TitleSlot.trailing, last - first);
      place(MacOs9TitleSlot.trailing, last - w, (height - h) ~/ 2, w);
      if (w > 0) last -= w + margin;
    }
    final (before, after) = gap;
    final picture = icon == 0 ? 0 : icon + 5;
    var words = 0, high = 0;
    if (hasChild(MacOs9TitleSlot.title)) {
      (words, high) = measure(
        MacOs9TitleSlot.title,
        last - first - 2 * (before + 3) - picture,
      );
    }
    final wide = picture + words;
    final x = math.max(
      first + before + 3,
      math.min((width - wide) ~/ 2, last - before - 3 - wide),
    );
    if (hasChild(MacOs9TitleSlot.icon)) {
      layoutChild(
        MacOs9TitleSlot.icon,
        BoxConstraints.tight(Size.square(grid.size(icon))),
      );
      place(MacOs9TitleSlot.icon, x, (height - icon) ~/ 2, icon);
    }
    if (hasChild(MacOs9TitleSlot.title)) {
      place(MacOs9TitleSlot.title, x + picture, (height - high) ~/ 2, words);
    }
    void lines(MacOs9TitleSlot slot, int from, int to) {
      if (!hasChild(slot)) return;
      final w = to - from < 4 ? 0 : to - from;
      layoutChild(slot, BoxConstraints.tight(Size(grid.size(w), size.height)));
      place(slot, from, 0, w);
    }

    if (wide == 0) {
      lines(MacOs9TitleSlot.start, first, last);
      lines(MacOs9TitleSlot.end, last, last);
    } else {
      lines(MacOs9TitleSlot.start, first, x - before);
      lines(MacOs9TitleSlot.end, x + wide + after, last);
    }
  }

  @override
  bool shouldRelayout(MacOs9TitleLayout oldDelegate) =>
      oldDelegate.grid != grid ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.start != start ||
      oldDelegate.end != end ||
      oldDelegate.margin != margin ||
      oldDelegate.gap != gap ||
      oldDelegate.icon != icon;
}
