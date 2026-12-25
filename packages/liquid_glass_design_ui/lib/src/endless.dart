import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// What moves without an end, such as a spinner or a caret: it moves only while it is drawn.
///
/// Its [value] counts steps of [every] since [start], as the clock has them. A frame that would change it while the step before has not been
/// painted stops it: what shows it is out of sight, scrolled away, offstage, in a tab kept alive or on a page under another. That step still
/// waits to be painted, inside a repaint boundary too, so the paint that shows it again comes; that paint calls [drawn], which starts it again
/// where the clock has it by then, as if it had gone on all along. So nothing out of sight asks for frames, and a page with one further down
/// can rest: on the web glass is compiled ahead only while nothing moves.
class Endless extends ChangeNotifier implements ValueListenable<int> {
  /// Steps of [every], on the frames of [vsync].
  Endless(TickerProvider vsync, this.every) {
    _ticker = vsync.createTicker(_tick);
  }

  /// How long a step lasts.
  final Duration every;

  late final Ticker _ticker;

  // The frame it counts from, once it has had one; the last step it told of; whether it goes; whether that step waits to be painted.
  Duration? _from;
  int _told = 0;
  bool _goes = false, _waits = false, _gone = false;

  /// Whether it goes, also while it waits out of sight.
  bool get goes => _goes;

  /// The steps since [start]. In a frame as the clock has it then, so that what comes back into sight is never behind.
  @override
  int get value {
    final from = _from, binding = SchedulerBinding.instance;
    if (!_goes ||
        from == null ||
        binding.schedulerPhase == SchedulerPhase.idle) {
      return _told;
    }
    return _at(binding.currentFrameTimeStamp, from);
  }

  int _at(Duration now, Duration from) =>
      (now - from).inMicroseconds ~/ every.inMicroseconds;

  /// Goes, from step 0.
  void start() {
    _goes = true;
    _from = null;
    _waits = false;
    if (!_ticker.isActive) _ticker.start();
    if (_told != 0) {
      _told = 0;
      notifyListeners();
    }
  }

  /// Stays where it is.
  void stop() {
    _goes = false;
    _ticker.stop();
  }

  /// For what shows it, as it paints: it goes on if it had stopped out of sight.
  void drawn() {
    _waits = false;
    if (_goes && !_ticker.isActive) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (_goes && !_gone && !_ticker.isActive) _ticker.start();
      });
    }
  }

  void _tick(Duration _) {
    // The step it told of last was not painted in its frame: it is out of sight. It waits to be painted, and that paint starts this again.
    if (_waits) return _ticker.stop();
    final now = SchedulerBinding.instance.currentFrameTimeStamp,
        step = _at(now, _from ??= now);
    if (step == _told) return;
    _told = step;
    _waits = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _ticker.dispose();
    super.dispose();
  }
}
