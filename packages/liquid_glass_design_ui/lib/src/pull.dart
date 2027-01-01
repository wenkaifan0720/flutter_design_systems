import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart' show Axis;

/// The finger that came down last on something that keeps the page from going back with it, though it does nothing with it itself: a slider's line
/// beside its knob. What scrolls there still takes it, as on an iPhone.
int? keptFinger;

/// One finger that pulls a lens along its row. It takes the finger at once, or as soon as it moves along the row, or whichever way it moves once
/// it has rested there; a list that scrolls across it wins otherwise.
class LensPull extends OneSequenceGestureRecognizer {
  /// Creates it.
  LensPull({super.debugOwner});

  /// Whether a touch is enough to take the finger.
  bool atOnce = false;

  /// Which way the row runs.
  Axis axis = Axis.horizontal;

  /// Whether a finger that leaves the row is let go of even when nothing else takes it.
  bool leaves = true;

  /// How long a finger may rest before it leaves and still leave with the speed it had. A mouse has stopped sooner.
  Duration rest = _stopped;
  static const _stopped = Duration(milliseconds: 40);

  /// Whether a finger or a mouse that comes down so can take the lens; always when null.
  bool Function(PointerDownEvent event)? reach;

  /// What came down last: a finger, a mouse or a pen.
  PointerDeviceKind? kind;

  /// Where the finger is, when it comes and when it moves.
  ValueChanged<Offset>? onDown, onMove;

  /// It has left, at so many points per second along the row: to the right, or down.
  ValueChanged<double>? onUp;

  /// Something else has taken it.
  VoidCallback? onCancel;

  // A finger that rests this long before it sets off has taken hold, whichever way it goes then: on iOS a page that scrolls hands a finger on to
  // what is under it after .15 s, and doesn't take it back from a control. It is taken [_heldWay] points on, a page takes it after 18.
  static const _hold = Duration(milliseconds: 150);
  static const _heldWay = 8.0;

  Offset? _start;
  Duration _came = Duration.zero;
  bool? _held; // known once it sets off
  final _way = <(Duration, double)>[]; // when it was where, lately
  bool _mine = false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _start == null &&
      event.buttons == kPrimaryButton &&
      (reach?.call(event) ?? true) &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _start = event.localPosition;
    kind = event.kind;
    _mine = false;
    _held = null;
    _came = event.timeStamp;
    _way
      ..clear()
      ..add((event.timeStamp, _along(event.localPosition)));
    onDown?.call(event.localPosition);
    if (atOnce) resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    final start = _start;
    if (start == null) return;
    if (event is PointerMoveEvent) {
      _note(event);
      final d = event.localPosition - start,
          along = _along(d).abs(),
          across = (axis == Axis.horizontal ? d.dy : d.dx).abs();
      if (!_mine) {
        if (d.distance > 3) _held ??= event.timeStamp - _came >= _hold;
        // A mouse is sure of its way at once; whatever could be dragged around the row would take it after a point or two.
        if (along > (event.kind == PointerDeviceKind.mouse ? 0 : 3) &&
                along > across ||
            (_held ?? false) && d.distance > _heldWay) {
          resolve(GestureDisposition.accepted);
        } else if (leaves &&
            across > computeHitSlop(event.kind, gestureSettings)) {
          resolve(GestureDisposition.rejected);
          return;
        }
      }
      if (_start != null) onMove?.call(event.localPosition);
    } else if (event is PointerUpEvent) {
      resolve(GestureDisposition.accepted);
      if (_start != null) {
        // A quick finger goes on up to where it leaves.
        final last = event.localPosition;
        if (_way.length > 1 && _along(last) != _way.last.$2) {
          _note(event);
          onMove?.call(last);
        }
        _start = null;
        onUp?.call(_speed(event.timeStamp));
      }
    } else if (event is PointerCancelEvent) {
      resolve(GestureDisposition.rejected);
      // Taken for good before, it isn't told of that.
      _lose();
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  void _note(PointerEvent event) => _way
    ..removeWhere(
      (p) => event.timeStamp - p.$1 > const Duration(milliseconds: 60),
    )
    ..add((event.timeStamp, _along(event.localPosition)));

  double _along(Offset point) => axis == Axis.horizontal ? point.dx : point.dy;

  // Over the last moves; 0 if it had stopped by [now]. Two moves are enough, which a quick flick may not exceed.
  double _speed(Duration now) {
    // From when it set off.
    while (_way.length > 2 && _way[0].$2 == _way[1].$2) {
      _way.removeAt(0);
    }
    if (_way.length < 2 ||
        now - _way.last.$1 >
            (kind == PointerDeviceKind.mouse ? _stopped : rest)) {
      return 0;
    }
    final time = (_way.last.$1 - _way.first.$1).inMicroseconds / 1e6;
    return time > .004 ? (_way.last.$2 - _way.first.$2) / time : 0;
  }

  @override
  void acceptGesture(int pointer) => _mine = true;

  @override
  void rejectGesture(int pointer) {
    stopTrackingPointer(pointer);
    _lose();
  }

  void _lose() {
    if (_start == null) return;
    _start = null;
    onCancel?.call();
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  // The part it belongs to goes with it: there is nothing left to put back, and nobody to tell.
  @override
  void dispose() {
    _start = null;
    super.dispose();
  }

  @override
  String get debugDescription => 'lens pull';
}
