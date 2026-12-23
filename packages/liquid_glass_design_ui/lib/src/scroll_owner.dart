import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Leaves a scroll with what it began on, as macOS does: a page that a wheel or a trackpad moves goes on moving when a date wheel, a
/// carousel or a list on it comes under the pointer, and a list at its end doesn't pass the rest on to the page.
///
/// Only a trackpad in a Mac app tells where a scroll ends, and it scrolls by gestures, which stay with what they began on anyway. For a
/// mouse's wheel, and for a trackpad in a browser, a pause ends it.
class ScrollOwner extends StatefulWidget {
  /// Holds the scrolls on [child].
  const ScrollOwner({super.key, required this.child});

  /// What scrolls, any number of lists in each other or beside each other.
  final Widget child;

  @override
  State<ScrollOwner> createState() => _ScrollOwnerState();
}

class _ScrollOwnerState extends State<ScrollOwner> {
  static const _pause = Duration(milliseconds: 250);

  // What the scroll began on, and when it last went on.
  ScrollableState? _owner;
  Duration _last = Duration.zero;

  // A scroll's first event, while the lists under the pointer settle who takes it.
  PointerScrollEvent? _open;

  // How far [event] goes along [list], and how far across it. Shift turns a mouse's wheel, as in every [Scrollable].
  (double, double) _split(ScrollableState list, PointerScrollEvent event) {
    final Offset(:dx, :dy) = event.scrollDelta;
    final turned =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.logicalKeysPressed.any(
          ScrollConfiguration.of(list.context).pointerAxisModifiers.contains,
        );
    return (axisDirectionToAxis(list.axisDirection) == Axis.horizontal) !=
            turned
        ? (dx, dy)
        : (dy, dx);
  }

  void _signal(PointerSignalEvent event) {
    if (event is PointerScrollInertiaCancelEvent) _owner = null;
    if (event is! PointerScrollEvent) return;
    final owner = _owner, since = event.timeStamp - _last;
    _last = event.timeStamp;
    // An event without a time, as a test sends, stands alone.
    if (owner != null &&
        owner.mounted &&
        event.timeStamp > Duration.zero &&
        since < _pause) {
      final (along, across) = _split(owner, event);
      // A swipe the other way is a new scroll.
      if (across.abs() <= 4 || across.abs() <= 2 * along.abs()) {
        GestureBinding.instance.pointerSignalResolver.register(event, (event) {
          owner.position.pointerScroll(
            axisDirectionIsReversed(owner.axisDirection) ? -along : along,
          );
          (event as PointerScrollEvent).respond(allowPlatformDefault: false);
        });
        return;
      }
    }
    _owner = null;
    _open = event;
    scheduleMicrotask(() => _open = null);
  }

  // The list that moves on a scroll's first event owns it, if the event goes its way more than across it.
  bool _moved(ScrollUpdateNotification notification) {
    if (_open case final event? when _owner == null) {
      final list = Scrollable.maybeOf(notification.context!);
      if (list == null) return false;
      final (along, across) = _split(list, event);
      if (along.abs() >= across.abs()) _owner = list;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: _moved,
        child: _First(onSignal: _signal, child: widget.child),
      );
}

// Hears a scroll before anything on [child] does: the first to ask for a scroll gets it.
class _First extends SingleChildRenderObjectWidget {
  const _First({required this.onSignal, required super.child});

  final ValueChanged<PointerSignalEvent> onSignal;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFirst(onSignal);

  @override
  void updateRenderObject(BuildContext context, _RenderFirst renderObject) =>
      renderObject.onSignal = onSignal;
}

class _RenderFirst extends RenderProxyBox {
  _RenderFirst(this.onSignal);

  ValueChanged<PointerSignalEvent> onSignal;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return hitTestChildren(result, position: position);
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerSignalEvent) onSignal(event);
  }
}
