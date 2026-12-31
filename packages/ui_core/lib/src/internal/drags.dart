// Drags that know when they are the control's and not the page's.
import 'dart:ui' show Size;

import 'package:flutter/gestures.dart';

/// What drags a control: a finger, a pen or a mouse. Two fingers on a trackpad
/// scroll the page, and a control they pass over keeps its value.
const Set<PointerDeviceKind> controlDragDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.mouse,
  PointerDeviceKind.unknown,
};

/// A drag in any direction that starts at once, also in a page that scrolls.
class PressPanRecognizer extends PanGestureRecognizer {
  /// Creates a drag for [debugOwner].
  PressPanRecognizer({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'press pan';
}

/// A drag along a ring. It starts when the finger moves along the ring, so that
/// other drags still scroll the page. With a mouse it starts at once.
class RingPanRecognizer extends PanGestureRecognizer {
  /// Creates a drag for [debugOwner].
  RingPanRecognizer({super.debugOwner});

  /// The size of the box with the ring.
  Size size = Size.zero;

  Offset? _from;
  Offset _at = Offset.zero;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _from = _at = event.localPosition;
    super.addAllowedPointer(event);
    if (event.kind == PointerDeviceKind.mouse) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) _at = event.localPosition;
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _from = null;
    super.didStopTrackingLastPointer(pointer);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      _goesRound(pointerDeviceKind) ||
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );

  bool _goesRound(PointerDeviceKind kind) {
    final from = _from;
    if (from == null) return false;
    final way = _at - from;
    if (way.distance <= computeHitSlop(kind, gestureSettings)) return false;
    final spoke = from - size.center(Offset.zero);
    if (spoke.distance < size.shortestSide / 4) return false;
    final along = (way.dy * spoke.dx - way.dx * spoke.dy).abs();
    final across = (way.dx * spoke.dx + way.dy * spoke.dy).abs();
    return along > across;
  }

  @override
  String get debugDescription => 'ring pan';
}
