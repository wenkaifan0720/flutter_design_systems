// Layout: the 12-column grid and a column whose rows take up the slack. Cards in a row share a height and their lists
// grow, so no card ends in a hole. Neither needs IntrinsicHeight, and neither crashes under a scroll view.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/part_layout.dart';
import 'theme.dart';

/// A row on the 12-column grid: `NeumorphicRow(spans: [7, 5], children: [a, b])`. From 1024 wide the sections sit side by side
/// and share a height, with 28 gutters, the air a soft shadow needs. Below that they stack with 28 between. It is the only
/// layout decision a page makes; a list beside the item it opens brings it down to a tablet with [from]. Spans are
/// shares of the row: `[6, 6]` and `[1, 1]` are both halves, and the row is always filled. Tab walks each section to its end before the next.
///
/// ```dart
/// NeumorphicRow(spans: [8, 4], children: [Text('Main'), Text('Aside')])
/// ```
class NeumorphicRow extends StatelessWidget {
  /// Creates a [NeumorphicRow].
  const NeumorphicRow({
    super.key,
    required this.spans,
    required this.children,
    this.from,
  });

  /// Each child's share of the row, in columns of the 12-column grid when they add up to 12; a child without one takes 1.
  final List<int> spans;

  /// The content widgets, in reading order.
  final List<Widget> children;

  /// Below the desk, the narrowest the row itself may be, as a window class of its own width, for its sections to sit
  /// side by side: [NeumorphicWindow.medium] for a list beside the item it opens, so a tablet's page (600 wide and up,
  /// past its rail) shows both and a choice never changes a pane below the fold, while a narrower one stacks rather
  /// than squeeze each section under a phone's column. Null, the default: side by side on the desk only (from
  /// [neumorphicDesktopBreakpoint], 1024).
  final NeumorphicWindow? from;

  @override
  Widget build(BuildContext context) {
    assert(spans.every((s) => s > 0));
    final from = this.from;
    if (NeumorphicTheme.of(context).desk) return _apart(context);
    if (from == null) return NeumorphicColumn(gap: 28, children: children);
    return LayoutBuilder(
      builder: (context, box) =>
          NeumorphicWindow.forWidth(box.maxWidth).index >= from.index
          ? _apart(context)
          : NeumorphicColumn(gap: 28, children: children),
    );
  }

  Widget _apart(BuildContext context) {
    final shares = [
      for (var i = 0; i < children.length; i++)
        i < spans.length ? math.max(0, spans[i]) : 1,
    ];
    return NeumorphicEqualRow(
      flex: shares,
      gap: 28,
      // A grid of as many columns as the spans add up to, so a span crosses its gutters and the row is filled.
      columns: math.max(1, shares.fold(0, (a, b) => a + b)),
      // Side by side, each section is a column of its own keylines: a page's halves don't share a row. Each is a
      // column for the keyboard too: Tab walks down one before the next, in the order a screen reader and a browser
      // read them, never across from a list's row to the pane beside it and back.
      children: [
        for (final child in children)
          RawKeylineRegion(
            label: 'column',
            child: FocusTraversalGroup(
              policy: FocusTraversalGroup.maybeOf(context),
              child: child,
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('spans', spans))
      ..add(EnumProperty<NeumorphicWindow>('from', from, defaultValue: null));
  }
}
