/// Two fingers that do something together. Inside ui_core; not exported.
library;

import 'package:flutter/gestures.dart';

/// Two fingers that go over things side by side, or tap one.
///
/// They have it as the second comes down, before the page scrolls. When the
/// first already does something else, as scroll the page, they do nothing, and
/// neither when they spread or pinch.
class TwoFingersRecognizer extends OneSequenceGestureRecognizer {
  /// Creates it for [debugOwner].
  TwoFingersRecognizer({
    super.debugOwner,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  }) : super(supportedDevices: const {PointerDeviceKind.touch});

  /// Called with the point between the fingers as they came down, once they
  /// have moved, or lift again.
  final void Function(Offset between) onStart;

  /// Called with the point between them as they move on.
  final void Function(Offset between) onUpdate;

  /// Called as one of them lifts.
  final void Function() onEnd;

  // How far they go together before it is more than a tap.
  static const _slop = 8.0;

  final Map<int, Offset> _from = {}, _at = {};
  bool _goes = false, _over = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_over || _from.length == 2) return;
    super.addAllowedPointer(event);
    _from[event.pointer] = _at[event.pointer] = event.position;
    if (_from.length == 2) resolve(GestureDisposition.accepted);
  }

  // A mouse beside a finger is none of its.
  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  static Offset _between(Map<int, Offset> two) =>
      (two.values.first + two.values.last) / 2;
  static double _apart(Map<int, Offset> two) =>
      (two.values.first - two.values.last).distance;

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _at[event.pointer] = event.position;
      if (_from.length == 2 && !_over) _moved();
    } else if (event is PointerUpEvent) {
      if (_from.length == 2 && !_over) {
        if (!_goes) onStart(_between(_from));
        onEnd();
      }
      _end();
    } else if (event is PointerCancelEvent) {
      if (_goes && !_over) onEnd();
      _end();
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  void _moved() {
    final to = _between(_at);
    if (_goes) return onUpdate(to);
    final one = _at.values.first - _from.values.first,
        other = _at.values.last - _from.values.last;
    if (one.dx * other.dx + one.dy * other.dy < 0) {
      // One goes one way and the other the other.
      if ((_apart(_at) - _apart(_from)).abs() > kTouchSlop) _end();
    } else if ((to - _between(_from)).distance > _slop) {
      _goes = true;
      onStart(_between(_from));
      onUpdate(to);
    }
  }

  // Nothing more until all fingers are up.
  void _end() {
    if (_over) return;
    _over = true;
    resolve(GestureDisposition.rejected);
  }

  @override
  void rejectGesture(int pointer) {
    if (_goes && !_over) onEnd();
    _over = true;
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _from.clear();
    _at.clear();
    _goes = _over = false;
  }

  @override
  String get debugDescription => 'two fingers';
}
