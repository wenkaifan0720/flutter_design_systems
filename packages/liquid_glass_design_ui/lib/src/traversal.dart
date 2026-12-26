import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:flutter/widgets.dart';

/// Tab's way over a page of glass: the bar, the page from top to bottom, and what is at its foot. [GlassHost] gives it to every page on it,
/// so an app writes nothing for it.
///
/// A page scrolls under its bars, so where things lie on the screen doesn't tell their order there: what has gone under a bar would come
/// between the bar's buttons, and Shift+Tab would jump from the page to the bar and back. Here a scroll view is walked as a whole, after
/// what lies over its top and before what lies over its foot, and so is a [FocusTraversalGroup] on the page. Everything else is in the
/// reading order.
///
/// A [FocusTraversalGroup] has a way of its own inside it. Give it this one where a page with its bars is in it:
///
/// ```dart
/// FocusTraversalGroup(policy: GlassTraversalPolicy(), child: page)
/// ```
class GlassTraversalPolicy extends ReadingOrderTraversalPolicy {
  /// Creates it.
  GlassTraversalPolicy({super.requestFocusCallback});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    // A browser hands an app the keyboard before its first page is laid out. One node has no order to find, and nodes without a place stay
    // as they came.
    if (descendants.length <= 1) return descendants;
    final nodes = [for (final node in descendants) (node, _viewsRound(node))];
    if (nodes.any(
      (it) =>
          !_isPlaced(it.$1.context) || it.$2.any((v) => !_isPlaced(v.context)),
    )) {
      return descendants;
    }
    return _walk(nodes, 0);
  }

  // Whether what is at [context] has been laid out, and so can be measured.
  static bool _isPlaced(BuildContext? context) =>
      switch (context?.findRenderObject()) {
        RenderBox(:final hasSize) => hasSize,
        RenderSliver(:final geometry) => geometry != null,
        _ => false,
      };

  // The way through [nodes], which are all in the first [depth] of the scroll views round them.
  static Iterable<FocusNode> _walk(
    List<(FocusNode, List<ScrollableState>)> nodes,
    int depth,
  ) {
    final still = <FocusNode>[],
        views = <ScrollableState, List<(FocusNode, List<ScrollableState>)>>{};
    for (final it in nodes) {
      if (it.$2.length > depth) {
        views.putIfAbsent(it.$2[depth], () => []).add(it);
      } else {
        still.add(it.$1);
      }
    }
    if (still.isEmpty && views.length == 1) {
      return _walk(views.values.first, depth + 1);
    }
    final places = {for (final node in still) node: node.rect},
        wholes = [
          for (final MapEntry(key: view, value: inside) in views.entries)
            _Whole(
              view.context,
              _between(
                _placeOf(view),
                places.values,
                sideways:
                    axisDirectionToAxis(view.axisDirection) == Axis.horizontal,
              ),
              _walk(inside, depth + 1),
            ),
          for (final MapEntry(key: node, value: place) in places.entries)
            if (_isGroup(node))
              _Whole(
                node.context!,
                _between(place, [
                  for (final other in places.entries)
                    if (other.key != node) other.value,
                ]),
                [node],
              ),
        ];
    final way = [
      for (final node in ReadingOrderTraversalPolicy.sort([
        for (final node in still)
          if (!_isGroup(node)) node,
        ...wholes,
      ]))
        if (node is _Whole) ...node.way else node,
    ];
    for (final whole in wholes) {
      whole.dispose();
    }
    return way;
  }

  // Whether [node] is a group's, which stands for all that is in it: nothing else that can't have the keyboard is sorted.
  static bool _isGroup(FocusNode node) => !node.canRequestFocus;

  // The scroll views round [node], the outermost first.
  static List<ScrollableState> _viewsRound(FocusNode node) {
    final views = <ScrollableState>[];
    node.context?.visitAncestorElements((element) {
      if (element case StatefulElement(state: final ScrollableState view)) {
        views.add(view);
      }
      return true;
    });
    return views.reversed.toList();
  }

  static Rect _placeOf(ScrollableState view) {
    final box = view.context.findRenderObject()! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  // What the parts that lie [over] it leave of [all]: between those at its top and those at its foot, and between those beside it, which are
  // higher than half of it, or in the middle of its height where it scrolls [sideways], as a carousel's arrows are.
  static Rect _between(Rect all, Iterable<Rect> over, {bool sideways = false}) {
    var Rect(:left, :top, :right, :bottom) = all;
    for (final part in over) {
      if (!part.overlaps(all)) continue;
      final from = part.center - all.center;
      if (part.height > all.height / 2 ||
          sideways && from.dy.abs() < all.height / 4) {
        // As large as it, or larger: it lies under it or beside it.
        if (part.width > all.width / 2) continue;
        if (from.dx < 0) {
          left = math.max(left, part.right);
        } else {
          right = math.min(right, part.left);
        }
      } else if (from.dy < 0) {
        top = math.max(top, part.bottom);
      } else {
        bottom = math.min(bottom, part.top);
      }
    }
    return Rect.fromLTRB(
      left,
      top,
      math.max(right, left + 1),
      math.max(bottom, top + 1),
    );
  }
}

// A scroll view or a group as one stop in the reading order, which Flutter sorts by the places of focus nodes.
class _Whole extends FocusNode {
  _Whole(this.context, this.rect, this.way);

  @override
  final BuildContext context;

  @override
  final Rect rect;

  // Tab's way through what is in it.
  final Iterable<FocusNode> way;
}

/// [child] as a stop of its own in Tab's way, which goes through it as over a page ([GlassTraversalPolicy]). Not exported.
class PageOrder extends StatefulWidget {
  /// Creates it.
  const PageOrder({super.key, required this.child});

  /// What it goes through.
  final Widget child;

  @override
  State<PageOrder> createState() => _PageOrderState();
}

class _PageOrderState extends State<PageOrder> {
  final _way = GlassTraversalPolicy();

  @override
  Widget build(BuildContext context) =>
      FocusTraversalGroup(policy: _way, child: widget.child);
}
