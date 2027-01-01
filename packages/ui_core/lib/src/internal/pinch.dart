/// Two fingers that spread or come together. Inside ui_core; not exported.
library;

import 'package:flutter/gestures.dart';

/// Hears two fingers that make something larger or smaller.
///
/// It takes them as the second comes down, before the page scrolls. When the
/// first already scrolls, it does nothing.
class PinchRecognizer extends OneSequenceGestureRecognizer {
  /// Creates it for [debugOwner].
  PinchRecognizer({super.debugOwner})
    : super(supportedDevices: const {PointerDeviceKind.touch});

  /// Called with how much larger it got since the last call, and the point
  /// between the fingers on the screen.
  void Function(double by, Offset between)? onUpdate;

  final Map<int, Offset> _at = {};
  double _apart = 0;
  bool _over = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_over || _at.length == 2) return;
    super.addAllowedPointer(event);
    _at[event.pointer] = event.position;
    if (_at.length < 2) return;
    _apart = _distance;
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  double get _distance => (_at.values.first - _at.values.last).distance;

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _at[event.pointer] = event.position;
      // Fingers that nearly touch say nothing.
      if (_at.length == 2 && !_over && _distance > 20 && _apart > 20) {
        onUpdate?.call(
          _distance / _apart,
          (_at.values.first + _at.values.last) / 2,
        );
      }
      if (_at.length == 2) _apart = _distance;
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_over) {
        _over = true;
        resolve(GestureDisposition.rejected);
      }
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void rejectGesture(int pointer) => _over = true;

  @override
  void didStopTrackingLastPointer(int pointer) {
    _at.clear();
    _over = false;
  }

  @override
  String get debugDescription => 'pinch';
}
