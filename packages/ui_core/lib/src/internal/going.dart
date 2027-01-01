/// A way through a scroll view that ends at a place which may move meanwhile.
/// Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Scrolls [position] in some time to where [target] is then. It goes by what
/// is left of the way, so that it ends there also when what is above turns out
/// higher or lower than it was.
class Going extends ScrollActivity {
  /// Creates it, for [ScrollPosition.beginActivity]. [position] has to be a
  /// [ScrollActivityDelegate].
  Going(
    this.position, {
    required this.target,
    required Duration duration,
    required this.curve,
    this.onArrived,
    this.onOver,
  }) : super(position as ScrollActivityDelegate) {
    _time =
        AnimationController(duration: duration, vsync: position.context.vsync)
          ..addListener(_tick)
          ..forward().whenComplete(() {
            if (!_isOver) delegate.goBallistic(0);
          });
  }

  /// What it scrolls.
  final ScrollPosition position;

  /// The scroll offset it goes to; null when the place is no longer there.
  final ValueGetter<double?> target;

  /// How its speed changes.
  final Curve curve;

  /// Called at the end of the way, if nobody took the page before.
  final VoidCallback? onArrived;

  /// Called when it ends in any way.
  final VoidCallback? onOver;

  late final AnimationController _time;
  final _done = Completer<void>();
  double _gone = 0;
  bool _isOver = false;

  /// Completes when it ends in any way.
  Future<void> get done => _done.future;

  void _tick() {
    final gone = curve.transform(_time.value), left = 1 - _gone;
    final part = left.abs() < precisionErrorTolerance
        ? 1.0
        : (gone - _gone) / left;
    _gone = gone;
    if (part == 0) return;
    final place = target();
    if (place == null) return delegate.goIdle();
    final to = clampDouble(
      place,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    delegate.setPixels(position.pixels + (to - position.pixels) * part);
    if (_time.isCompleted) onArrived?.call();
  }

  @override
  bool get isScrolling => true;

  @override
  bool get shouldIgnorePointer => true;

  @override
  double get velocity => 0;

  @override
  void dispose() {
    _isOver = true;
    onOver?.call();
    _time.dispose();
    _done.complete();
    super.dispose();
  }
}
