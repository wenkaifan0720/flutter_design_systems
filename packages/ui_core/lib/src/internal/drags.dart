// Drags that know when they are the control's and not the page's.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// What drags a control: a finger, a pen or a mouse. Two fingers on a trackpad
/// scroll the page, and a control they pass over keeps its value.
const Set<PointerDeviceKind> controlDragDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.mouse,
  PointerDeviceKind.unknown,
};

/// How wide the strip at a page's leading edge is from which a finger swipes
/// back, as on iOS.
const double swipeBackEdge = 20;

/// Whether a finger at [at], in the whole window, is where it swipes the page of
/// [context] back.
bool swipesBack(BuildContext context, Offset at) {
  final route = ModalRoute.of(context);
  if (route == null || !route.popGestureEnabled) return false;
  final inPage = route.subtreeContext, page = inPage?.findRenderObject();
  if (inPage == null || page is! RenderBox || !page.hasSize) return false;
  final x = page.globalToLocal(at).dx,
      room = MediaQuery.maybePaddingOf(inPage) ?? EdgeInsets.zero;
  return switch (Directionality.of(context)) {
    TextDirection.ltr => x < math.max(room.left, swipeBackEdge),
    TextDirection.rtl =>
      page.size.width - x < math.max(room.right, swipeBackEdge),
  };
}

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

/// A drag along [axis], which is the control's only when it [canStart] that way.
/// Otherwise it goes on to what scrolls round it.
class AlongPanRecognizer extends PanGestureRecognizer {
  /// Creates a drag for [debugOwner].
  AlongPanRecognizer({super.debugOwner, super.supportedDevices}) {
    onlyAcceptDragOnThreshold = true;
  }

  /// The direction it goes.
  Axis axis = Axis.horizontal;

  /// Whether a drag this way, less than 0 to the left or up, does something.
  bool Function(double way, PointerDeviceKind kind)? canStart;

  /// Where the pointer came down.
  Offset get from => _from;
  Offset _from = Offset.zero;
  Offset _at = Offset.zero;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _from = _at = event.localPosition;
    super.addAllowedPointer(event);
  }

  @override
  void addAllowedPointerPanZoom(PointerPanZoomStartEvent event) {
    _from = _at = Offset.zero;
    super.addAllowedPointerPanZoom(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) _at = event.localPosition;
    if (event is PointerPanZoomUpdateEvent) _at = event.localPan;
    super.handleEvent(event);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) {
    final way = _at - _from;
    final (along, across) = axis == Axis.horizontal
        ? (way.dx, way.dy)
        : (way.dy, way.dx);
    return along.abs() > computeHitSlop(pointerDeviceKind, gestureSettings) &&
        along.abs() >= across.abs() &&
        (canStart?.call(along, pointerDeviceKind) ?? true);
  }

  @override
  String get debugDescription => 'pan along';
}

/// A mouse's drag, which starts a little later than Flutter's: a click that
/// slips by a pixel is a click.
class SlopDragRecognizer extends MultiDragGestureRecognizer {
  /// Creates a drag for [debugOwner] that starts after [slop] pixels.
  SlopDragRecognizer({required super.debugOwner, this.slop = 5, this.hold});

  /// How far the mouse goes first.
  final double slop;

  /// How long a finger rests until the press is the drag's alone, which then
  /// still waits for it to move. Null leaves a press that rests to others.
  final Duration? hold;

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) =>
      _SlopPointer(slop, hold, event.position, event.kind, gestureSettings);

  @override
  String get debugDescription => 'mouse drag';
}

class _SlopPointer extends MultiDragPointerState {
  _SlopPointer(
    this._slop,
    Duration? hold,
    super.initialPosition,
    super.kind,
    super.gestureSettings,
  ) {
    if (hold != null) {
      _resting = Timer(hold, () => resolve(GestureDisposition.accepted));
    }
  }

  final double _slop;
  Timer? _resting;

  // The press is the drag's as soon as nothing else wants it; the drag still
  // waits for the hand to move.
  GestureMultiDragStartCallback? _starter;

  bool get _moved => pendingDelta!.distance > _slop;

  @override
  void checkForResolutionAfterMove() {
    if (!_moved) return;
    if (_starter case final start?) {
      _starter = null;
      start(initialPosition);
    } else {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) {
    _resting?.cancel();
    _moved ? starter(initialPosition) : _starter = starter;
  }

  @override
  void rejected() {
    _resting?.cancel();
    super.rejected();
  }

  @override
  void dispose() {
    _resting?.cancel();
    super.dispose();
  }
}
