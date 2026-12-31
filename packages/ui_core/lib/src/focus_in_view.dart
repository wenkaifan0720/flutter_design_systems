import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Focuses [node] and always scrolls it into view: use it as the
/// [FocusTraversalPolicy.requestFocusCallback] of an app.
///
/// After the page was scrolled with the mouse, Flutter's own can leave the
/// focused control out of view. A `RawReadingOrderTraversalPolicy` has this
/// already. For a policy of your own, put it round the pages of the app:
///
/// ```dart
/// FocusTraversalGroup(
///   policy: ReadingOrderTraversalPolicy(requestFocusCallback: rawFocusInView),
///   child: const SizedBox(),
/// )
/// ```
///
/// A widget with a [FocusTraversalGroup] of its own should pass on
/// `FocusTraversalGroup.maybeOf(context)?.requestFocusCallback`.
///
/// {@category Accessibility}
void rawFocusInView(
  FocusNode node, {
  ScrollPositionAlignmentPolicy? alignmentPolicy,
  double? alignment,
  Duration? duration,
  Curve? curve,
}) {
  final before = <ScrollPosition, double>{
    for (
      var scrollable = _scrollableRound(node.context);
      scrollable != null;
      scrollable = _scrollableRound(scrollable.context)
    )
      if (scrollable.position.hasPixels)
        scrollable.position: scrollable.position.pixels,
  };
  FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
    node,
    alignmentPolicy: alignmentPolicy,
    alignment: alignment,
    duration: duration,
    curve: curve,
  );
  final other = switch (alignmentPolicy) {
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd =>
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart =>
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    _ => null,
  };
  if (other == null) return;
  // As Scrollable.ensureVisible goes out from one scroll view to the next.
  RenderObject? target;
  var from = node.context;
  while (from != null) {
    final scrollable = Scrollable.maybeOf(from);
    final object = from.findRenderObject();
    if (scrollable == null || object == null) return;
    if (!_fillsView(scrollable.position, object, target ?? object)) {
      unawaited(
        scrollable.position.ensureVisible(
          object,
          alignmentPolicy: other,
          duration: duration ?? Duration.zero,
          curve: curve ?? Curves.ease,
          targetRenderObject: target,
        ),
      );
    }
    target ??= object;
    _leaveRoom(
      scrollable.position,
      object,
      target,
      from: before[scrollable.position],
      duration: duration,
      curve: curve,
    );
    from = scrollable.context;
  }
}

ScrollableState? _scrollableRound(BuildContext? context) =>
    context == null ? null : Scrollable.maybeOf(context);

// How far from the view's edge a control stands that was scrolled to.
const double _room = 12;

// Scrolls the view at [position] round [object], which stood at [from], on
// until [target], in [object], has [_room] to the edge it came in at. One in
// sight, one longer than the view and a page of a page view stay.
void _leaveRoom(
  ScrollPosition position,
  RenderObject object,
  RenderObject target, {
  required double? from,
  Duration? duration,
  Curve? curve,
}) {
  final viewport = RenderAbstractViewport.maybeOf(object);
  if (viewport == null ||
      from == null ||
      position is PageMetrics ||
      !position.hasContentDimensions) {
    return;
  }
  double toReveal(double alignment) =>
      viewport.getOffsetToReveal(target, alignment, axis: position.axis).offset;
  final atStart = toReveal(0);
  final atEnd = toReveal(1);
  if (atEnd > atStart || (from >= atEnd && from <= atStart)) return;
  final room = math.min(_room, (atStart - atEnd) / 2);
  final to = (from < atEnd ? atEnd + room : atStart - room).clamp(
    position.minScrollExtent,
    position.maxScrollExtent,
  );
  unawaited(
    position.moveTo(to, duration: duration, curve: curve ?? Curves.ease),
  );
}

// Whether [target], in [object] in the scroll view at [position], is longer
// than the view and some of it shows: it can't show whole, and stays as
// Flutter has brought it in.
bool _fillsView(
  ScrollPosition position,
  RenderObject object,
  RenderObject target,
) {
  final viewport = RenderAbstractViewport.maybeOf(object);
  if (viewport == null || !position.hasPixels) return false;
  double toReveal(double alignment) =>
      viewport.getOffsetToReveal(target, alignment, axis: position.axis).offset;
  final atStart = toReveal(0);
  final atEnd = toReveal(1);
  final view = position.viewportDimension;
  return atEnd > atStart &&
      position.pixels > atStart - view &&
      position.pixels < atEnd + view;
}
