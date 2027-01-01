/// The drag of an item to another place in its list. Inside ui_core; not
/// exported.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'edge_scroll.dart';

/// Lets the drag that [recognizer] starts scroll the list round [context] while
/// it is near an end of what the page's bars leave of it.
///
/// Flutter's list scrolls only once the item is past its edge, and under a bar
/// that is too late. [held] tells whether the list still holds the item.
void scrollAtEdges(
  MultiDragGestureRecognizer recognizer,
  BuildContext context, {
  required bool Function() held,
}) {
  final begin = recognizer.onStart;
  recognizer.onStart = (at) {
    final drag = begin?.call(at),
        list = context.mounted ? Scrollable.maybeOf(context) : null;
    return drag == null || list == null ? drag : _ReorderDrag(drag, list, held);
  };
}

class _ReorderDrag implements Drag {
  _ReorderDrag(this._drag, ScrollableState list, this._held) {
    _edges = EdgeScroll(
      list,
      pull: EdgePull.carries,
      held: _held,
      // Another item is under the pointer, which rests.
      onScrolled: () => _drag.update(DragUpdateDetails(globalPosition: _at)),
    );
  }

  final Drag _drag;
  final bool Function() _held;
  late final EdgeScroll _edges;
  Offset _at = Offset.zero;

  @override
  void update(DragUpdateDetails details) {
    if (!_held()) return;
    _at = details.globalPosition;
    _drag.update(details);
    _edges.follow(_at);
  }

  @override
  void end(DragEndDetails details) {
    _edges.stop();
    if (_held()) _drag.end(details);
  }

  @override
  void cancel() {
    _edges.stop();
    if (_held()) _drag.cancel();
  }
}

/// Keeps a dragged item from going past the edge of [list] while there is more
/// to scroll to, so that Flutter's list doesn't scroll as well.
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
