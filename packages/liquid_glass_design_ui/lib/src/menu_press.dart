import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// A mouse's or a trackpad's press on what opens a menu, heard as it comes down: Apple's menu is open before a click is over. It is this one's
/// alone, so that nothing else hears a click, and it goes on with the pointer until that is let go.
class MenuPress extends OneSequenceGestureRecognizer {
  /// Creates it.
  MenuPress() : super(supportedDevices: const {PointerDeviceKind.mouse});

  /// Whether this press opens the menu.
  bool Function(PointerDownEvent event)? opens;

  /// Down, gone on to, and let go at a place on the screen.
  ValueChanged<Offset>? onPress, onMove, onUp;

  /// Lost to something else.
  VoidCallback? onLost;

  Offset _from = Offset.zero;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      (opens?.call(event) ?? false) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _from = event.position;
    resolve(GestureDisposition.accepted);
  }

  @override
  void acceptGesture(int pointer) => onPress?.call(_from);

  @override
  void rejectGesture(int pointer) => stopTrackingPointer(pointer);

  @override
  void handleEvent(PointerEvent event) {
    switch (event) {
      case PointerMoveEvent():
        onMove?.call(event.position);
      case PointerUpEvent():
        onUp?.call(event.position);
      case PointerCancelEvent():
        onLost?.call();
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'menu press';
}
