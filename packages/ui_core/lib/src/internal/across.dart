/// A finger that goes over the cards of a grid. Inside ui_core; not exported.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart' show Axis;

/// A finger that goes across the way the page scrolls.
///
/// It has it before a swipe back or a page beside would. When it goes more the
/// way the page scrolls it leaves it to the page, also if it turns later.
class AcrossRecognizer extends OneSequenceGestureRecognizer {
  /// Creates it for [debugOwner].
  AcrossRecognizer({
    super.debugOwner,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  }) : super(
         supportedDevices: const {
           PointerDeviceKind.touch,
           PointerDeviceKind.stylus,
           PointerDeviceKind.invertedStylus,
         },
       );

  /// The way the page scrolls.
  Axis page = Axis.vertical;

  /// Called with where the finger came down, once it goes across.
  final void Function(Offset from) onStart;

  /// Called with where it is as it moves on, any way.
  final void Function(Offset at) onUpdate;

  /// Called as it lifts.
  final void Function() onEnd;

  // How far it goes before it is clear which way, as on iOS 27.2.
  static const _slop = 6.0;

  Offset? _from;
  bool _goes = false, _over = false;

  // A second finger is none of its.
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _from == null && super.isPointerAllowed(event);

  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _from = event.position;
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      if (_goes) {
        onUpdate(event.position);
      } else if (!_over) {
        _moved(event.position);
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (_goes) onEnd();
      if (!_goes && !_over) resolve(GestureDisposition.rejected);
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  void _moved(Offset to) {
    final way = to - _from!;
    if (way.distance < _slop) return;
    final (across, along) = switch (page) {
      Axis.vertical => (way.dx.abs(), way.dy.abs()),
      Axis.horizontal => (way.dy.abs(), way.dx.abs()),
    };
    if (across < along) {
      _over = true;
      return resolve(GestureDisposition.rejected);
    }
    resolve(GestureDisposition.accepted);
    if (_over) return;
    _goes = true;
    onStart(_from!);
    onUpdate(to);
  }

  @override
  void rejectGesture(int pointer) => _over = true;

  @override
  void didStopTrackingLastPointer(int pointer) {
    _from = null;
    _goes = _over = false;
  }

  @override
  String get debugDescription => 'across';
}
