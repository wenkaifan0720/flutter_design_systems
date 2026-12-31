/// The clock of a motion that repeats without an end, such as a spinner.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// The clock of a motion that repeats without an end, such as a spinner or a
/// blinking caret.
///
/// [start] and [dispose] it in a `State`. Read [value] or [step] as you paint:
///
/// ```dart
/// class SpinnerPainter extends CustomPainter {
///   SpinnerPainter(this.loop) : super(repaint: loop);
///
///   final RawLoop loop;
///
///   @override
///   void paint(Canvas canvas, Size size) => canvas.drawArc(
///     Offset.zero & size,
///     loop.value * 2 * math.pi,
///     math.pi / 2,
///     false,
///     Paint()
///       ..style = PaintingStyle.stroke
///       ..strokeWidth = 2,
///   );
///
///   @override
///   bool shouldRepaint(SpinnerPainter old) => old.loop != loop;
/// }
/// ```
///
/// It asks for no frames while what it moves is out of sight. With [steps] it
/// moves in steps, and asks for none between two of them. In a browser
/// something small that turns moves 30 times a second: tell its size with
/// [across].
///
/// {@category Motion & haptics}
class RawLoop extends ChangeNotifier {
  /// A clock that stands still until [start].
  RawLoop({
    required TickerProvider vsync,
    required this.time,
    this.steps,
    this.across,
    this.together = false,
  }) : assert(time > Duration.zero, 'A round takes some time.'),
       assert(steps == null || steps > 0, 'A round has a step at least.') {
    _ticker = vsync.createTicker(_tick);
  }

  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  // At 30 frames a second the end of an arc this large moves by about two
  // points a frame, no more than such an arc is thick. A larger one would be
  // seen to jump.
  static const double _small = 22;
  static const Duration _pause = Duration(microseconds: 33333);

  // The next frame is asked for this much ahead of its time, so that it isn't
  // the one after.
  static const Duration _early = Duration(milliseconds: 8);

  static final Set<RawLoop> _all = {};

  /// Whether something moves on the screen now that repeats without an end,
  /// also between two of its steps.
  ///
  /// Ask for it beside [SchedulerBinding.hasScheduledFrame] before work that
  /// would make a spinner stop. What only blinks, with steps of a quarter of a
  /// second or more, doesn't count.
  static bool get anyMoves => _all.any((loop) => loop._moves);

  /// The time of one round.
  Duration time;

  /// In how many steps a round goes; null for a smooth motion.
  final int? steps;

  /// How large what turns with it is, in logical pixels; null where nothing
  /// turns. A browser draws the whole page again for each frame, so there
  /// something small moves only 30 times a second, which is still smooth.
  double? across;

  /// Whether it goes along with the others that are together and have the same
  /// [time]: it starts where they are in their round. Use it for what moves as
  /// one, such as the skeletons on a page.
  final bool together;

  late final Ticker _ticker;
  Timer? _next;

  // The frame it runs from, and how far it was then; how far it has told.
  Duration? _from;
  Duration _before = Duration.zero, _told = Duration.zero;
  // Whether nobody has read what it told last.
  bool _unread = false;
  bool _runs = false, _gone = false;

  /// Whether it runs, also while what it moves is out of sight.
  bool get isRunning => _runs;

  /// How far the round has gone, from 0 to 1.
  double get value =>
      (_read().inMicroseconds % time.inMicroseconds) / time.inMicroseconds;

  /// The step of the round, from 0 to one less than [steps]; 0 without steps.
  int get step => switch (steps) {
    final steps? => _read().inMicroseconds ~/ _step!.inMicroseconds % steps,
    null => 0,
  };

  Duration? get _step => steps == null ? null : time ~/ steps!;

  bool get _moves =>
      (_ticker.isTicking || _next != null) &&
      (_step ?? Duration.zero) < const Duration(milliseconds: 250);

  Duration _read() {
    final binding = SchedulerBinding.instance;
    // In a frame it is what the clock has then, so that what comes back into
    // sight is never behind.
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      return _told;
    }
    _unread = false;
    final from = _from;
    if (!_runs || from == null) return _told;
    if (!_ticker.isActive && _next == null) {
      // It had stopped out of sight.
      binding.addPostFrameCallback((_) => _go());
    }
    return _at(binding.currentFrameTimeStamp - from);
  }

  Duration _at(Duration since) {
    final all = _before + since, step = _step;
    if (step == null) return all;
    return step * ((all + _ahead(step)).inMicroseconds ~/ step.inMicroseconds);
  }

  static Duration _ahead(Duration step) =>
      step > _early * 2 ? _early : step ~/ 2;

  // For how long it needs no frame; null needs the next one.
  Duration? _rest(Duration since) {
    if (_step case final step?) {
      return _at(since) + step - _ahead(step) - _before - since;
    }
    final across = this.across;
    if (!onWeb || across == null) return null;
    final round = time.inMicroseconds / Duration.microsecondsPerSecond;
    return across <= _small * round ? _pause - _early : null;
  }

  /// Runs, from where it stands.
  void start() {
    if (_runs) return;
    _runs = true;
    final other = together
        ? _all.where((loop) => loop.together && loop.time == time).firstOrNull
        : null;
    _before = other?._before ?? _told;
    // Started in a frame it counts from that one, as an AnimationController.
    final binding = SchedulerBinding.instance;
    _from =
        other?._from ??
        switch (binding.schedulerPhase) {
          SchedulerPhase.idle || SchedulerPhase.postFrameCallbacks => null,
          _ => binding.currentFrameTimeStamp,
        };
    _unread = false;
    _all.add(this);
    _go();
  }

  /// Runs from the start of a round.
  void restart() {
    stop();
    final moved = _told != Duration.zero;
    _told = Duration.zero;
    start();
    if (moved) notifyListeners();
  }

  /// Stays where it is.
  void stop() {
    _runs = false;
    _all.remove(this);
    _next?.cancel();
    _next = null;
    _ticker.stop();
  }

  // Asks for the next frame.
  void _go() {
    _next = null;
    if (_runs && !_gone && !_ticker.isActive) _ticker.start();
  }

  void _tick(Duration _) {
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    final since = now - (_from ??= now);
    final at = _at(since);
    if (at != _told) {
      // What it told last was never painted: it is out of sight. That paint
      // still waits, and will read it and set it going again.
      if (_unread) return _ticker.stop();
      _told = at;
      _unread = true;
      notifyListeners();
    }
    if (!_runs) return;
    if (_rest(since) case final rest? when rest > Duration.zero) {
      _ticker.stop();
      _next = Timer(rest * timeDilation, _go);
    }
  }

  @override
  void dispose() {
    _gone = true;
    stop();
    _ticker.dispose();
    super.dispose();
  }
}
