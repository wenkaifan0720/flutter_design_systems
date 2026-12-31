/// The order in which Tab goes through a page with a scroll view.
library;

import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:flutter/widgets.dart';

import 'focus_in_view.dart';

/// The order in which Tab goes through a page: from top to bottom in the
/// reading direction, and through a scroll view to its end before it goes on.
///
/// Flutter's [ReadingOrderTraversalPolicy] goes by where a control is now. In a
/// long form with a button below it, Tab goes from the last field in view to
/// the button, and then to the fields that are scrolled away. This one goes to
/// the button last. Of two lists beside each other it finishes the first before
/// it goes to the second.
///
/// What lies over a scroll view comes before it at the top, like a bar, and
/// after it at the bottom, like a footer or a round button.
///
/// Put it round the pages of the app:
///
/// ```dart
/// FocusTraversalGroup(
///   policy: RawReadingOrderTraversalPolicy(),
///   child: const SizedBox(),
/// )
/// ```
///
/// {@category Accessibility}
class RawReadingOrderTraversalPolicy extends ReadingOrderTraversalPolicy {
  /// The order. [requestFocusCallback] focuses a control and scrolls it into
  /// view.
  RawReadingOrderTraversalPolicy({super.requestFocusCallback = rawFocusInView});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final views = <FocusNode, List<ScrollableState>>{
      for (final node in descendants) node: _viewsRound(node),
    };
    if (views.entries.every(
      (entry) => entry.value.isEmpty && entry.key.canRequestFocus,
    )) {
      return super.sortDescendants(descendants, currentNode);
    }
    // A browser can hand over the keyboard before the first page is laid out.
    if (views.entries.any(
      (entry) =>
          !_isPlaced(entry.key.context) ||
          entry.value.any((view) => !_isPlaced(view.context)),
    )) {
      return descendants;
    }
    return _sorted(views.keys, views, 0);
  }

  static bool _isPlaced(BuildContext? context) =>
      switch (context?.findRenderObject()) {
        RenderBox(:final hasSize) => hasSize,
        RenderSliver(:final geometry) => geometry != null,
        _ => false,
      };

  // The scroll views round [node], the outermost first.
  static List<ScrollableState> _viewsRound(FocusNode node) {
    final views = <ScrollableState>[];
    var view = node.context?.findAncestorStateOfType<ScrollableState>();
    while (view != null) {
      views.add(view);
      view = view.context.findAncestorStateOfType<ScrollableState>();
    }
    return views.reversed.toList();
  }

  // [nodes] in order, all of them in the same [depth] scroll views.
  static List<FocusNode> _sorted(
    Iterable<FocusNode> nodes,
    Map<FocusNode, List<ScrollableState>> views,
    int depth,
  ) {
    final places = <_Place>[];
    final inView = <ScrollableState, List<FocusNode>>{};
    for (final node in nodes) {
      final around = views[node]!;
      if (around.length == depth) {
        places.add(_Place(node.rect, node.context!, [node]));
      } else {
        (inView[around[depth]] ??= []).add(node);
      }
    }
    if (places.isEmpty && inView.length == 1) {
      return _sorted(inView.values.single, views, depth + 1);
    }
    for (final MapEntry(key: view, value: nodes) in inView.entries) {
      places.add(
        _Place(
          _rectOf(view),
          view.context,
          _sorted(nodes, views, depth + 1),
          view: view,
        ),
      );
    }
    final alone = <_Place>[];
    final all = [
      for (final place in places)
        if (place._isWhole) place,
    ];
    for (final place in places) {
      final under = place._under(all);
      if (under == null) {
        alone.add(place);
      } else if (under._isBefore(place)) {
        under.before.add(place);
      } else {
        under.after.add(place);
      }
    }
    final sorted = <FocusNode>[];
    void add(Iterable<_Place> places) {
      for (final place in ReadingOrderTraversalPolicy.sort(places)) {
        place as _Place;
        add(place.before);
        sorted.addAll(place.content);
        add(place.after);
      }
    }

    add(alone);
    for (final place in places) {
      place.dispose();
    }
    return sorted;
  }

  static Rect _rectOf(ScrollableState view) {
    final box = view.context.findRenderObject()! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }
}

// A control, a group or a whole scroll view, as Flutter's sort takes it: by its
// [rect] and the reading direction at its [context].
class _Place extends FocusNode {
  _Place(this.rect, this.context, this.content, {this.view});

  @override
  final Rect rect;

  @override
  final BuildContext context;

  final ScrollableState? view;

  // The control or the group, or what is in the scroll view, in order.
  final List<FocusNode> content;

  // What lies over the scroll view or the group.
  final List<_Place> before = [];
  final List<_Place> after = [];

  // Whether it holds more than one control: a node that can't take the focus
  // is a group's.
  bool get _isWhole => view != null || !content.single.canRequestFocus;

  double get _area => rect.width * rect.height;

  // The smallest of [wholes] that this one lies over.
  _Place? _under(List<_Place> wholes) {
    _Place? under;
    for (final place in wholes) {
      if (place != this &&
          place._area > _area &&
          place.rect.contains(rect.center) &&
          (under == null || place._area < under._area)) {
        under = place;
      }
    }
    return under;
  }

  // Whether [over] lies at the start of this one, not at its end.
  bool _isBefore(_Place over) {
    final at = over.rect.center;
    final view = this.view;
    if (view == null ||
        axisDirectionToAxis(view.axisDirection) == Axis.vertical) {
      return at.dy < rect.center.dy;
    }
    final direction = context
        .getInheritedWidgetOfExactType<Directionality>()
        ?.textDirection;
    return (at.dx < rect.center.dx) == (direction != TextDirection.rtl);
  }
}
