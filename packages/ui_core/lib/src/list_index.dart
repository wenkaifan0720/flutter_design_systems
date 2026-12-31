import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'sliver_list.dart';

/// The lists beside which an index stands, for the jump.
class ListIndexLists {
  /// The lists, in the order they came.
  final lists = <RenderRawSliverList>{};

  /// Whether the scroll view is on its way to a section.
  bool jumping = false;

  /// Every section with a label, from the top: its list and its row there.
  List<(String, RenderRawSliverList, int)> sections() {
    final there = [
      for (final list in lists)
        if (list.attached && list.geometry != null) (_topOf(list), list),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [
      for (final (_, list) in there)
        for (final row in list.labels.keys.toList()..sort())
          (list.labels[row]!, list, row),
    ];
  }

  static double _topOf(RenderRawSliverList list) =>
      RenderAbstractViewport.of(list).getOffsetToReveal(list, 0).offset;

  /// Where the row [row] of [list] begins in the scroll view.
  static double offsetOf(RenderRawSliverList list, int row) =>
      _topOf(list) + list.offsetOf(row);

  /// Scrolls [position] at once so that the row [row] of [list] begins [under] its top.
  void jump(
    ScrollPosition position,
    RenderRawSliverList list,
    int row,
    double under,
  ) {
    final to = math.max(position.minScrollExtent, offsetOf(list, row) - under),
        here = _topOf(list);
    for (final other in lists) {
      if (!other.attached || other.geometry == null) continue;
      if (identical(other, list)) {
        other.land(index: row);
      } else {
        other.land(after: _topOf(other) > here);
      }
    }
    jumping = true;
    position
      ..jumpTo(
        clampDouble(to, position.minScrollExtent, position.maxScrollExtent),
      )
      // The end of the list may be known only once the rows are there: how far it can go is asked again then.
      ..correctBy(to - position.pixels);
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        jumping = false;
        for (final list in lists) {
          list.landed();
        }
      })
      ..ensureVisualUpdate();
  }
}

/// Keeps a scroll view in its bounds as it lands at a section, in the same frame.
class ListIndexPhysics extends ScrollPhysics {
  /// Creates it.
  const ListIndexPhysics(this.lists, {super.parent});

  /// The lists that are scrolled.
  final ListIndexLists lists;

  @override
  ListIndexPhysics applyTo(ScrollPhysics? ancestor) =>
      ListIndexPhysics(lists, parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) => lists.jumping
      ? clampDouble(
          newPosition.pixels,
          newPosition.minScrollExtent,
          newPosition.maxScrollExtent,
        )
      : super.adjustPositionForNewDimensions(
          oldPosition: oldPosition,
          newPosition: newPosition,
          isScrolling: isScrolling,
          velocity: velocity,
        );
}
