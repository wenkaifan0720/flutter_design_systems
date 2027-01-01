/// What covers the page while a pointer carries something over it. Inside
/// ui_core; not exported.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Covers the page while something is carried over it, with the [cursor] of that.
///
/// If it [hidesHover], nothing below it lights up under the mouse, opens a
/// tooltip or sets the cursor: only a place that takes the thing answers. A
/// wheel still scrolls what is below.
class CarriedCover extends SingleChildRenderObjectWidget {
  /// Covers the page below [child].
  const CarriedCover({
    super.key,
    required this.isCarried,
    required this.cursor,
    required this.hidesHover,
    super.child,
  });

  /// Whether a pointer has the thing now. On its way home it has not, and the
  /// page has the mouse again.
  final ValueGetter<bool> isCarried;

  /// The cursor over the whole page.
  final MouseCursor cursor;

  /// Whether the page below doesn't know of the mouse.
  final bool hidesHover;

  /// Hit tests the page below at [position] of the view as if nothing were
  /// carried.
  static HitTestResult below(Offset position, int viewId) {
    final result = HitTestResult();
    _RenderCover._isAway = true;
    try {
      WidgetsBinding.instance.hitTestInView(result, position, viewId);
    } finally {
      _RenderCover._isAway = false;
    }
    return result;
  }

  HitTestBehavior get _behavior =>
      hidesHover ? HitTestBehavior.opaque : HitTestBehavior.translucent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCover(isCarried, cursor: cursor, hitTestBehavior: _behavior);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderCover)
      ..isCarried = isCarried
      ..cursor = cursor
      ..hitTestBehavior = _behavior;
  }
}

class _RenderCover extends RenderMouseRegion {
  _RenderCover(this.isCarried, {super.cursor, super.hitTestBehavior});

  ValueGetter<bool> isCarried;

  static bool _isAway = false;

  // What a trackpad that scrolls began on.
  List<HitTestEntry> _scrolled = const [];

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_isAway && isCarried() && super.hitTest(result, position: position);

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (behavior != HitTestBehavior.opaque) return;
    final whole = event.original ?? event;
    final heard = switch (event) {
      PointerSignalEvent() => _hiddenAt(whole),
      PointerPanZoomStartEvent() => _scrolled = _hiddenAt(whole),
      PointerPanZoomUpdateEvent() || PointerPanZoomEndEvent() => _scrolled,
      _ => const <HitTestEntry>[],
    };
    for (final entry in heard) {
      entry.target.handleEvent(whole.transformed(entry.transform), entry);
    }
  }

  // What the cover keeps the event from. What is round the cover has it.
  List<HitTestEntry> _hiddenAt(PointerEvent event) {
    final round = <Object>{WidgetsBinding.instance};
    for (RenderObject? object = this; object != null; object = object.parent) {
      round.add(object);
    }
    return [
      for (final entry in CarriedCover.below(event.position, event.viewId).path)
        if (!round.contains(entry.target)) entry,
    ];
  }
}
