/// The drag of an item to another place in its list. Inside ui_core; not
/// exported.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'edge_scroll.dart';

/// A drag that scrolls the list round it while it is near an end of what the
/// page's bars leave of that.
class ScrollsAtEdges implements Drag {
  /// Scrolls [list] for [_drag] while that is [held], and calls [onScrolled] once
  /// another item is under the pointer.
  ScrollsAtEdges(
    this._drag,
    ScrollableState list, {
    required bool Function() held,
    required VoidCallback onScrolled,
  }) : _edges = EdgeScroll(
         list,
         pull: EdgePull.carrying,
         held: held,
         onScrolled: onScrolled,
       );

  final Drag _drag;
  final EdgeScroll _edges;

  @override
  void update(DragUpdateDetails details) {
    _drag.update(details);
    _edges.follow(details.globalPosition);
  }

  @override
  void end(DragEndDetails details) {
    _edges.stop();
    _drag.end(details);
  }

  @override
  void cancel() {
    _edges.stop();
    _drag.cancel();
  }
}

/// Keeps a dragged item from going past the edge of [list] while there is more
/// to scroll to.
class StaysInView implements DragBoundaryDelegate<Rect> {
  /// Keeps it in [list], and in the app's own [boundary].
  StaysInView(this.list, this.boundary);

  /// The list, or the page that it is in.
  final ScrollableState? list;

  /// The [DragBoundary] round the list.
  final DragBoundaryDelegate<Rect>? boundary;

  // Where the pointer has the item, and how far past the edge it is let.
  double? _top;
  double _over = 0;

  @override
  bool isWithinBoundary(Rect draggedObject) =>
      nearestPositionWithinBoundary(draggedObject) == draggedObject;

  @override
  Rect nearestPositionWithinBoundary(Rect draggedObject) {
    final item =
        boundary?.nearestPositionWithinBoundary(draggedObject) ?? draggedObject;
    final moved = (item.top - (_top ?? item.top)).abs();
    _top = item.top;
    final list = this.list, box = list?.context.findRenderObject();
    if (list == null || box is! RenderBox || !box.hasSize) return item;
    final view = MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        ),
        position = list.position,
        over = item.top < view.top
            ? item.top - view.top
            : math.max(0.0, item.bottom - view.bottom);
    if (over == 0 || item.height > view.height) {
      _over = over;
      return item;
    }
    final more = (over > 0) == axisDirectionIsReversed(position.axisDirection)
        ? position.pixels > position.minScrollExtent
        : position.pixels < position.maxScrollExtent;
    // At the end of the list it goes after the pointer again, without a jump.
    _over = more
        ? 0
        : over.sign * math.min(over.abs(), _over.abs() + 2 * moved);
    return item.shift(Offset(0, _over - over));
  }
}
