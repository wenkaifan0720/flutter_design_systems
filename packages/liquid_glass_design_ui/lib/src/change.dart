import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'laws.dart';
import 'needs.dart';

/// What can change about a pane of glass without moving it.
typedef GlassLook = ({
  GlassKind kind,
  bool dark,
  bool dense,
  bool contrast,
  Color? tint,
  bool column,
});

/// The look of glass at [context].
GlassLook lookOf(
  BuildContext context,
  GlassKind kind,
  Brightness? brightness, [
  Color? tint,
]) {
  final needs = Needs.of(context);
  return (
    kind: kind,
    dark:
        (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark,
    dense: needs.dense,
    contrast: needs.contrast,
    tint: tint,
    column:
        kind == GlassKind.regular &&
        context.dependOnInheritedWidgetOfExactType<ColumnGlass>() != null,
  );
}

/// Regular glass under it is a column's, along a side of the screen: a sidebar's or an inspector's. Apple's column follows the page under
/// it more closely than a bar's does, all the way to white, and its colours stand out more. Not exported: Apple has no such glass for apps.
class ColumnGlass extends InheritedWidget {
  /// Makes the regular glass in [child] a column's.
  const ColumnGlass({super.key, required super.child});

  @override
  bool updateShouldNotify(ColumnGlass oldWidget) => false;
}

/// Turns glass from one look into another.
class GlassChange extends ChangeNotifier {
  /// Starts with nothing to do.
  GlassChange(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  /// How long it takes, in seconds.
  static const duration = .49;

  /// How light and dark change over: the light one grows like time to the power of 1.62, and goes the same way back.
  static Curve curve({required bool dark}) =>
      dark ? const _Fade().flipped : const _Fade();

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  GlassLook? _to;
  double _time = 0;

  /// What it looked like before; null when nothing changes.
  GlassLook? get before => _before;
  GlassLook? _before;

  /// How much of the new look there is, 0 to 1.
  double get share {
    final from = _before, to = _to;
    if (from == null || to == null) return 1;
    return (from.dark == to.dark ? Curves.easeInOut : curve(dark: to.dark))
        .transform(_time.clamp(0, 1));
  }

  /// Turns [from] into [to], at once if [still]. Halfway back, it goes back from there.
  void go(GlassLook from, GlassLook to, {bool still = false}) {
    if (still) return end();
    _time = _before == to ? 1 - _time : 0;
    _before = from;
    _to = to;
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  /// Is done at once.
  void end() {
    _ticker.stop();
    _before = null;
  }

  void _tick(Duration now) {
    _time += (now - _last).inMicroseconds / 1e6 / duration;
    _last = now;
    if (_time >= 1 || _before == _to) end();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class _Fade extends Curve {
  const _Fade();

  @override
  double transformInternal(double t) => math.pow(t, 1.62).toDouble();
}
