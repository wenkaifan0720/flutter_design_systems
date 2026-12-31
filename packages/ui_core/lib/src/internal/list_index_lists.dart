import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ChangeNotifier, clampDouble;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

import '../sliver_list.dart';

/// A section with a label: its list, and the row it begins with there.
typedef ListIndexSection = ({String label, RenderRawSliverList list, int row});

/// The lists beside which an index stands. Tells when their labels change.
class ListIndexLists extends ChangeNotifier {
  final _lists = <RenderRawSliverList>{};

  /// Whether the scroll view is on its way to a section.
  bool get jumping => _jumping;
  bool _jumping = false;

  /// [list] is there.
  void add(RenderRawSliverList list) {
    if (_lists.add(list)) notifyListeners();
  }

  /// [list] is gone.
  void remove(RenderRawSliverList list) {
    if (_lists.remove(list)) notifyListeners();
  }

  /// The labels of a list are others.
  void changed() => notifyListeners();

  // The lists of the outermost scroll view, from its top. In the order of its
  // children, which stands before any of them is laid out.
  List<RenderRawSliverList> _there() {
    final views = {
      for (final list in _lists)
        if (list.attached) RenderAbstractViewport.of(list),
    };
    if (views.isEmpty) return const [];
    final found = <RenderRawSliverList>[];
    void look(RenderObject object) {
      if (object is RenderRawSliverList) {
        if (_lists.contains(object)) found.add(object);
      } else if (object is RenderSliver) {
        object.visitChildren(look);
      }
    }

    views.reduce((a, b) => b.depth < a.depth ? b : a).visitChildren(look);
    return found;
  }

  /// Every section with a label, from the top.
  List<ListIndexSection> sections() => [
    for (final list in _there())
      for (final row in list.indexLabels.keys.toList()..sort())
        (label: list.indexLabels[row]!, list: list, row: row),
  ];

  static double _topOf(RenderRawSliverList list) =>
      RenderAbstractViewport.of(list).getOffsetToReveal(list, 0).offset;

  /// What scrolls [section].
  static ScrollPosition? positionOf(ListIndexSection section) =>
      switch (RenderAbstractViewport.maybeOf(section.list)) {
        RenderViewportBase(:final ScrollPosition offset) => offset,
        _ => null,
      };

  /// The last of [sections] that begins at most [under] the top of what shows,
  /// or the first.
  static int current(List<ListIndexSection> sections, double under) {
    if (sections.isEmpty) return -1;
    final position = positionOf(sections.first);
    if (position == null || !position.hasPixels) return 0;
    final at = position.pixels + under + 1;
    var last = 0;
    RenderRawSliverList? list;
    var top = 0.0;
    for (final (i, section) in sections.indexed) {
      if (!identical(section.list, list)) {
        list = section.list;
        top = _topOf(list);
      }
      if (top + section.list.offsetOf(section.row) > at) break;
      last = i;
    }
    return last;
  }

  /// Scrolls at once so that [section] begins [under] the top of what shows.
  void jump(ListIndexSection section, double under) {
    final position = positionOf(section);
    if (position == null || !position.hasContentDimensions) return;
    final there = _there(), top = _topOf(section.list);
    final to = math.max(
      position.minScrollExtent,
      top + section.list.offsetOf(section.row) - under,
    );
    var after = false;
    for (final list in there) {
      if (identical(list, section.list)) {
        list.land(index: section.row);
        after = true;
      } else {
        list.land(after: after);
      }
    }
    final near = clampDouble(
      to,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _jumping = true;
    position
      ..jumpTo(near)
      // Only with the rows there is it known how far it can go: this has it
      // asked again then. Not back to where a listener moved it from.
      ..correctBy(to - near);
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _jumping = false;
        for (final list in there) {
          list.landed();
        }
      })
      ..ensureVisualUpdate();
  }
}

/// The lists of the index around.
class ListIndexScope extends InheritedWidget {
  /// Creates it.
  const ListIndexScope({super.key, required this.lists, required super.child});

  /// What they tell.
  final ListIndexLists lists;

  @override
  bool updateShouldNotify(ListIndexScope old) => !identical(old.lists, lists);
}

/// The app's way to scroll, less its scrollbar while an index stands in its
/// place, and with a list that stays in its bounds as it lands at a section.
class ListIndexScrolling extends ScrollBehavior {
  /// Creates it.
  const ListIndexScrolling(this.parent, this.lists, {required this.bar});

  /// The app's.
  final ScrollBehavior parent;

  /// The lists that are scrolled.
  final ListIndexLists lists;

  /// Whether the scrollbar stays.
  final bool bar;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _LandingPhysics(lists, parent: parent.getScrollPhysics(context));

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => bar || axisDirectionToAxis(details.direction) == Axis.horizontal
      ? parent.buildScrollbar(context, child, details)
      : child;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => parent.buildOverscrollIndicator(context, child, details);

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      parent.getPlatform(context);

  @override
  Set<PointerDeviceKind> get dragDevices => parent.dragDevices;

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      parent.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      parent.pointerAxisModifiers;

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      parent.velocityTrackerBuilder(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => parent.getKeyboardDismissBehavior(context);

  @override
  bool shouldNotify(ListIndexScrolling oldDelegate) =>
      bar != oldDelegate.bar ||
      !identical(lists, oldDelegate.lists) ||
      parent.runtimeType != oldDelegate.parent.runtimeType ||
      !identical(parent, oldDelegate.parent) &&
          parent.shouldNotify(oldDelegate.parent);
}

class _LandingPhysics extends ScrollPhysics {
  const _LandingPhysics(this.lists, {super.parent});

  final ListIndexLists lists;

  @override
  _LandingPhysics applyTo(ScrollPhysics? ancestor) =>
      _LandingPhysics(lists, parent: buildParent(ancestor));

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
