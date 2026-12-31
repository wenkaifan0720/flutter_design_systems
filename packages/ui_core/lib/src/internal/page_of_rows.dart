// How far Page Up and Page Down go in a list of rows: by as many rows as show,
// less one, so that a row from before stays in view.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How many rows a page of the list of [rows] has: those that show whole, less
/// one. At least one.
int pageOfRows(Iterable<RenderObject?> rows) {
  Rect? view;
  var whole = 0;
  for (final row in rows) {
    if (row is! RenderBox || !row.attached || !row.hasSize) continue;
    view ??= _viewOf(row);
    final top = row.localToGlobal(Offset.zero).dy;
    final bottom = row.localToGlobal(Offset(0, row.size.height)).dy;
    if (top >= view.top - 0.5 && bottom <= view.bottom + 0.5) whole++;
  }
  return math.max(1, whole - 1);
}

// What shows of the lists round [row].
Rect _viewOf(RenderBox row) {
  var view = Rect.largest;
  RenderObject? round = row.parent;
  while (round != null) {
    if (round is RenderView) {
      view = view.intersect(Offset.zero & round.size);
    } else if (round is RenderBox &&
        round is RenderAbstractViewport &&
        round.hasSize) {
      view = view.intersect(round.localToGlobal(Offset.zero) & round.size);
    }
    round = round.parent;
  }
  return view;
}

/// The row [by] rows on from [from] in a list of [count] rows, or the first or
/// the last one. If that can't be used, the nearest one that can: further on, or
/// else back. Null when none can.
int? rowAPageOn(
  int from,
  int by, {
  required int count,
  required bool Function(int row) isEnabled,
}) {
  if (count == 0) return null;
  final to = (from + by).clamp(0, count - 1);
  final on = by > 0 ? 1 : -1;
  for (var i = to; i >= 0 && i < count; i += on) {
    if (isEnabled(i)) return i;
  }
  for (var i = to - on; i >= 0 && i < count; i -= on) {
    if (isEnabled(i)) return i;
  }
  return null;
}

/// Scrolls the lists round the row at [context] up or down until it shows. Not
/// sideways, where a row can be wider than the view.
void showRow(BuildContext context) {
  RenderObject? row;
  var from = context;
  while (true) {
    final list = Scrollable.maybeOf(from);
    final object = from.findRenderObject();
    if (list == null || object == null) return;
    if (list.position.axis == Axis.vertical) {
      for (final edge in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        list.position
            .ensureVisible(
              object,
              alignmentPolicy: edge,
              targetRenderObject: row,
            )
            .ignore();
      }
    }
    row ??= object;
    from = list.context;
  }
}
