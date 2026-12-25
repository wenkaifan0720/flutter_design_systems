import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart'
    show
        GestureBinding,
        PointerCancelEvent,
        PointerDeviceKind,
        PointerDownEvent,
        PointerEvent,
        PointerMoveEvent,
        PointerPanZoomEndEvent,
        PointerPanZoomStartEvent,
        PointerPanZoomUpdateEvent,
        PointerScrollEvent,
        PointerUpEvent;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/widgets.dart';

/// Follows the page of a [ScrollController] for a bar that gives way while the page scrolls, and tells it when to go and when to come back:
/// one set of rules for a tab bar that shrinks and for a bar at the top that goes up out of sight. Not exported.
///
/// The bar goes after [down] points down in one go, by a finger and the throw it gives, a wheel, a trackpad, the keys or the scroll bar.
/// It comes back after [up] points up, where that is asked; where the page cannot scroll that far; where the app puts the page at its top at once;
/// where a finger pulls the page on past its end; and at the top only if the page gets there at speed: under a finger at [quick] points a
/// second or more, told once the finger lifts, however long it was held there; run there by a throw, at any speed; moved there by a wheel,
/// the keys or the app, at the same speed as a finger.
@internal
class PageFollow {
  /// Follows nothing until [follow] is given a controller.
  PageFollow({
    required this.away,
    required this.back,
    this.moved,
    this.settled,
  }) {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
  }

  /// Tells the bar to go.
  final VoidCallback away;

  /// Tells the bar to come back.
  final VoidCallback back;

  /// Each move of the page past [start], in points, down positive: for a bar that goes with the page while it goes.
  final ValueChanged<double>? moved;

  /// Told when the last finger lifts, and when a scroll that no finger moves comes to rest.
  final VoidCallback? settled;

  /// How far down in one go the bar goes after.
  double down = 64;

  /// How far up it comes back after; never on the way up when null.
  double? up;

  /// How far below its top the page starts to count on its way down: a large title goes up with the page first.
  double start = 0;

  /// Whether it only keeps up with the page and tells nothing, as while search is open in a tab bar.
  bool paused = false;

  /// How fast a page that gets to its top under a finger brings the bar back, in points a second (Apple's: at 390 not, at 500 always,
  /// between them either way).
  static const quick = 450.0;

  // A finger that pulls the page this far past its end brings the bar back.
  static const _past = 8.0;

  ScrollController? _controller;
  bool _done = false;

  // The page followed: where it was last seen, where this scroll began or last turned, and which way it went (1 down, -1 up); the fingers,
  // pointers and trackpad touches down.
  ScrollPosition? _position;
  double? _seen;
  double _from = 0;
  int _way = 0;
  final _still = Stopwatch()..start();
  final _held = <int>{};
  // How fast each finger or trackpad touch down moves; whether the page runs on after a throw, with no finger on it; whether it got to its
  // top quickly under a finger; how fast it last moved towards its top, in points a second, when, and whether by the frame's clock (a throw,
  // the keys, the app) or by the input's (a finger, a wheel).
  final _speeds = <int, _Stretch>{};
  bool _thrown = false, _quickTop = false, _byFrame = false;
  final _page = _Stretch();
  Duration _stamp = Duration.zero;

  /// Whether a finger, a pointer or a touch on a trackpad is down.
  bool get held => _held.isNotEmpty;

  /// Whether the page runs on after a throw, with no finger on it.
  bool get thrown => _thrown;

  /// Follows the page of [controller], from where it is: its first scroll counts in full.
  void follow(ScrollController? controller) {
    if (!identical(controller, _controller)) {
      _controller?.removeListener(_scrolled);
      _controller = controller?..addListener(_scrolled);
    }
    _attach();
    // The page may take the controller after the bar is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_done) _attach();
    });
  }

  /// Counts from where the page is now: whatever it still does, as a throw that goes on, does not make the bar go again at once.
  void restart() => _from = _position?.pixels ?? _from;

  /// Stops following.
  void dispose() {
    _done = true;
    _controller?.removeListener(_scrolled);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    _position?.isScrollingNotifier.removeListener(_began);
  }

  void _attach() {
    final c = _controller,
        p = c != null && c.positions.length == 1 ? c.position : null;
    if (identical(p, _position)) return;
    _position?.isScrollingNotifier.removeListener(_began);
    _position = p?..isScrollingNotifier.addListener(_began);
    _seen = p != null && p.hasPixels ? p.pixels : null;
    _from = _seen ?? 0;
    _way = 0;
  }

  // A finger, a press of a pointer or a touch on a trackpad begins a gesture of its own: what came before it does not count.
  void _pointer(PointerEvent event) {
    _stamp = event.timeStamp;
    if (event is PointerScrollEvent) _thrown = false;
    if (event is PointerMoveEvent ||
        event is PointerPanZoomUpdateEvent ||
        event is PointerUpEvent) {
      _speeds[event.pointer]?.add(
        event.timeStamp,
        event is PointerPanZoomUpdateEvent ? event.pan.dy : event.position.dy,
      );
    }
    if (event is PointerUpEvent || event is PointerPanZoomEndEvent) {
      if (_held.remove(event.pointer)) _let(_speeds.remove(event.pointer));
    } else if (event is PointerCancelEvent) {
      if (_held.remove(event.pointer) && _held.isEmpty) settled?.call();
      _speeds.remove(event.pointer);
    }
    if (event is! PointerDownEvent && event is! PointerPanZoomStartEvent) {
      return;
    }
    _held.add(event.pointer);
    _thrown = _quickTop = false;
    // A mouse moves a page by its scroll bar, the other way and further: the page's own speed counts.
    if (event.kind != PointerDeviceKind.mouse) {
      _speeds[event.pointer] = _Stretch()
        ..add(
          event.timeStamp,
          event is PointerPanZoomStartEvent ? 0 : event.position.dy,
        );
    }
    final p = _position;
    if (p != null && p.hasPixels) _from = p.pixels;
  }

  // How fast the fingers down move the page towards its top; the page's own speed under a mouse.
  double get _towards {
    if (_speeds.isEmpty) return _page.speed;
    var most = 0.0;
    for (final s in _speeds.values) {
      most = math.max(most, s.speed);
    }
    return most;
  }

  // The last finger lifts, moving at [speed]'s pace. At the top, or pulled on past it, the bar comes back if the page got there quickly or
  // is let go of quickly; elsewhere a throw runs on.
  void _let(_Stretch? speed) {
    if (_held.isNotEmpty) return;
    final p = _position, quick = _quickTop;
    _quickTop = false;
    if (p != null && p.hasPixels) {
      if (p.pixels <= p.minScrollExtent + .5) {
        if (quick || (speed?.speed ?? 0) >= PageFollow.quick) back();
      } else {
        // Still moving once let go of: thrown.
        _thrown = p.isScrollingNotifier.value;
      }
    }
    settled?.call();
  }

  // A scroll begins or ends. After a pause what came before does not count; a wheel's steps, each a scroll of its own, follow closely and add
  // up.
  void _began() {
    final p = _position;
    if (p != null && !p.isScrollingNotifier.value && _held.isEmpty) {
      _thrown = false;
      settled?.call();
    }
    if (p == null || !p.isScrollingNotifier.value || !p.hasPixels) return;
    if (_still.elapsedMilliseconds > 500) _from = p.pixels;
  }

  void _scrolled() {
    _attach();
    final p = _position;
    if (p == null ||
        p.axis != Axis.vertical ||
        !p.hasPixels ||
        !p.hasContentDimensions) {
      return;
    }
    final at = p.pixels, before = _seen ?? at;
    _seen = at;
    _still.reset();
    // How fast it goes towards its top. A throw, the keys and the app move it in frames; a finger and a wheel as their input comes.
    final s = SchedulerBinding.instance,
        byFrame = s.schedulerPhase == SchedulerPhase.transientCallbacks;
    if (byFrame != _byFrame) {
      _byFrame = byFrame;
      _page.clear();
    }
    _page.add(byFrame ? s.currentSystemFrameTimeStamp : _stamp, -at);
    if (paused) return;
    final top = p.minScrollExtent, end = p.maxScrollExtent;
    // Moved at once, by the app (a jump, a page put back where it was): that does not count, but at the top the bar is whole. A finger, a
    // wheel, a trackpad, the keys and the scroll bar all move the page over time.
    final moving = p.isScrollingNotifier.value;
    // Whole where the page cannot scroll as far as the bar goes after, and where a finger pulls it on past its end; a fling that runs on
    // past the end and springs back leaves it as it is.
    if (end - top - start < down ||
        (!moving && at <= top + .5) ||
        (_held.isNotEmpty && at > end + _past)) {
      _from = at;
      return back();
    }
    // Within the page, past what goes first.
    final first = top + start,
        inside =
            math.min(math.max(at, first), end) -
            math.min(math.max(before, first), end);
    if (inside != 0) moved?.call(inside);
    if (at <= top + .5) {
      // Under a finger: the speed it gets to the top at, or is pulled on past it at, counts once the finger lifts (see _let). Run there by a
      // throw, at any speed; by a wheel, the keys or the app, at speed.
      if (_held.isNotEmpty) {
        if (at < before && _towards >= quick) _quickTop = true;
      } else if (before > top + .5 && (_thrown || _page.speed >= quick)) {
        _from = at;
        return back();
      }
    } else if (_held.isNotEmpty) {
      _quickTop = false;
    }
    final step = at - before;
    if (step == 0) return;
    final way = step > 0 ? 1 : -1;
    if (way != _way) {
      _way = way;
      _from = before;
    }
    // Past either end the page only springs back: that does not count.
    final up = this.up;
    if (way > 0 && at - math.max(_from, first) >= down) {
      away();
    } else if (way < 0 && up != null && math.min(_from, end) - at >= up) {
      back();
    }
  }
}

// How fast something goes, in points a second, over the last 50 ms at least: input that stalls and then comes in a bunch counts at the
// speed it went, not at the speed it was handed on.
class _Stretch {
  static const _span = Duration(milliseconds: 50);
  final _times = <Duration>[];
  final _places = <double>[];

  void add(Duration time, double place) {
    _times.add(time);
    _places.add(place);
    // The last one at least 50 ms before the latest, and all after it.
    while (_times.length > 2 && time - _times[1] >= _span) {
      _times.removeAt(0);
      _places.removeAt(0);
    }
  }

  void clear() {
    _times.clear();
    _places.clear();
  }

  double get speed {
    if (_times.length < 2) return 0;
    final gap = (_times.last - _times.first).inMicroseconds;
    return gap <= 0 ? 0 : (_places.last - _places.first) / gap * 1e6;
  }
}
