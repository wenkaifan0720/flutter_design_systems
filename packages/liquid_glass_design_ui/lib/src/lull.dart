import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'around.dart';

/// Finds moments in which nobody is doing anything, for work that would be felt otherwise.
class Lull {
  /// Starts to listen, also to the page [around] the app, whose lulls are longer unless the app is the main thing there. [dispose] ends it.
  /// What moves without an end, such as a spinner, holds a lull off for good, or for [_most] after the last touch where it is asked for soon.
  ///
  /// [_briefly] is for much work of a moment each, whose programs are there already: one such follows another at once, also while something
  /// moves, and waits for no news of the frames.
  Lull([this._around, this._most, this._briefly = false]) {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    HardwareKeyboard.instance.addHandler(_key);
    if (frames && !_briefly) {
      SchedulerBinding.instance.addTimingsCallback(_tell);
    }
    _around?.listen(() => _quiet = _main ? 0 : _still - _reading);
    _all.add(this);
  }

  static final _all = <Lull>{};

  /// Tells that something comes in that is read as it does, such as the words of an answer. A stop would be seen there, so it counts as a touch.
  static void read() {
    for (final lull in _all) {
      lull._quiet = 0;
    }
  }

  // Ours, in ms. A lull is a second with nobody doing anything: who taps or scrolls does so again before long. Who reads a page with examples
  // takes longer, so since that page was opened or scrolled it is three. A mouse that moves may be on its way to a button, until it has been
  // still for 300. It looks every 50. Work of 8 is not felt, and a frame takes 17. For news of a frame it waits 2 looks: in a browser
  // Flutter tells of frames no sooner than 100 after it last did, with the next one drawn.
  static const _still = 1000,
      _reading = 3000,
      _aiming = 300,
      _step = 50,
      _felt = 8,
      _frame = 17,
      _news = 2,
      _beside = 500;

  // It looks that often for a minute, then once a second, and after ten minutes no more: what never rests then goes without.
  static const _often = 60000, _seldom = 1000, _longest = 600000;

  static int _next(int waited) => waited < _often ? _step : _seldom;

  /// Whether it has given up. Then [next] and [settled] come back at once, and nothing should be done any more.
  bool get over => _over;
  var _over = false;

  final Around? _around;
  final Duration? _most;
  final bool _briefly;

  final _held = <int>{};

  final _visit = Completer<void>();

  /// Comes back once somebody has come to the app: a finger, a mouse that only passes over it, or a key.
  Future<void> get visit => _visit.future;

  void _come() {
    if (!_visit.isCompleted) _visit.complete();
  }

  late final bool _main = _around?.main ?? true;

  // How long ago somebody last did something, in ms. Around an example it counts from below nothing, as its page is read for longer.
  late int _quiet = _main ? _still : _still - _reading;

  void _pointer(PointerEvent event) {
    _come();
    switch (event) {
      case PointerHoverEvent():
        _quiet = math.min(_quiet, _still - _aiming);
        return;
      case PointerEnterEvent() ||
          PointerExitEvent() ||
          PointerAddedEvent() ||
          PointerRemovedEvent():
        return;
      case PointerDownEvent() || PointerPanZoomStartEvent():
        _held.add(event.pointer);
      case PointerUpEvent() || PointerCancelEvent() || PointerPanZoomEndEvent():
        _held.remove(event.pointer);
      default:
    }
    _quiet = 0;
  }

  bool _key(KeyEvent event) {
    _come();
    _quiet = 0;
    return false;
  }

  bool get _moves => SchedulerBinding.instance.hasScheduledFrame;

  bool _calm({required bool soon, required bool beside}) =>
      _held.isEmpty &&
      (beside
          ? _quiet >= _beside
          : _quiet >= _still &&
                (!_moves ||
                    soon &&
                        _quiet >= (_most?.inMilliseconds ?? double.infinity)));

  /// Whether to wait for each frame to be drawn. Flutter 3.47 shows an empty page on the web if a picture is read back while a frame is on
  /// its way. A test may ask for it.
  static var frames = kIsWeb;

  // The number of the last frame known to be drawn.
  int? _told;

  void _tell(List<FrameTiming> timings) => _told = timings.last.frameNumber;

  /// Whether the last frame has been drawn.
  bool get drawn =>
      !frames ||
      _briefly ||
      !RendererBinding.instance.sendFramesToEngine ||
      _told == PlatformDispatcher.instance.frameData.frameNumber;

  /// Comes back once the last frame has been drawn. The browser keeps the news of a frame that follows another closely until the next one, so
  /// where none comes this asks for it.
  Future<void> settled() async {
    for (var i = 1, waited = 0; !drawn && !_over; i++) {
      final step = _next(waited);
      await Future<void>.delayed(Duration(milliseconds: step));
      if (i % _news == 0) SchedulerBinding.instance.scheduleFrame();
      _over = (waited += step) >= _longest;
    }
  }

  /// Comes back once nothing has been pressed, scrolled or typed for a moment and nothing moves. Of several apps on a page one at a time comes
  /// back.
  ///
  /// [soon] is for what can't wait for good: it is let through while something moves, a second at least after the last of its kind.
  ///
  /// [beside] is for what is done beside the page: half a second after the last touch is enough, whatever moves.
  ///
  /// [after] something that worked so long that it could be felt a frame has room in any case. On the web an app may draw on the page's own
  /// thread, and what is done there without a pause holds the page: it then hears of no touch and draws no frame.
  ///
  /// Tells whether it had to wait longer than that, and calls [waits] when it starts to.
  Future<bool> next({
    Duration after = Duration.zero,
    bool soon = false,
    bool beside = false,
    VoidCallback? waits,
  }) async {
    var waited = 0;
    await Future<void>.delayed(
      after.inMilliseconds < _felt
          ? Duration.zero
          : const Duration(milliseconds: _frame),
    );
    for (
      var i = 1;
      !_over &&
          (!_calm(soon: soon, beside: beside) ||
              !drawn ||
              !(_around?.turn() ?? true));
      i++
    ) {
      if (waited == 0) waits?.call();
      final step = _next(waited);
      await Future<void>.delayed(Duration(milliseconds: step));
      _quiet += step;
      _over = (waited += step) >= _longest;
      if (!_calm(soon: soon, beside: beside)) {
        _around?.rest();
      } else if (!drawn && i % _news == 0) {
        SchedulerBinding.instance.scheduleFrame();
      }
    }
    if (_most case final most? when _moves && !_briefly) {
      _quiet = math.min(_quiet, most.inMilliseconds - _still);
    }
    return waited > 0;
  }

  /// Stops listening.
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    HardwareKeyboard.instance.removeHandler(_key);
    if (frames && !_briefly) {
      SchedulerBinding.instance.removeTimingsCallback(_tell);
    }
    _around?.leave();
    _all.remove(this);
  }
}
