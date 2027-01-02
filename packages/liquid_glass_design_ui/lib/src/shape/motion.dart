/// How one shape goes over into another, from frame to frame. Not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'content.dart';
import 'flow.dart';
import 'picture.dart';

/// How a shape changes into another.
enum ShapeChange {
  /// It flows into it, as a liquid does.
  flow,

  /// It fades out as the other fades in. What both have stays.
  fade,

  /// At once.
  none,
}

/// Parts of a shape on their way in or out, or those that stay.
class ShapeVeil {
  ShapeVeil._(
    this.content,
    this._parts, {
    required this.from,
    required this.to,
    required this.time,
    required this.curve,
    this.flow,
  });

  /// What they are parts of.
  final ShapeContent content;

  // Each, and how far from its place it was when this began.
  final Map<int, Offset> _parts;

  /// How much of them there was when it began, and will be.
  final double from, to;

  /// How long it takes, in seconds, and along which curve.
  final double time;

  /// See [time].
  final Curve curve;

  /// A flow that was still on its way when something else was to come.
  final ShapeFlow? flow;

  double _at = 0;
  double get _share => curve.transform(_at);

  /// How much of them is seen.
  double get strength => lerpDouble(from, to, _share)!.clamp(0, 1);

  /// Each part, and how far from its place it is.
  List<(int, Offset)> get places => [
    for (final MapEntry(key: part, value: off) in _parts.entries)
      (part, off * (1 - _share)),
  ];
}

/// Shows one shape after the other, each coming out of the one before.
class ShapeMotion extends ChangeNotifier {
  /// Starts with nothing.
  ShapeMotion(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// What is there, or comes.
  ShapeContent? get now => _now;
  ShapeContent? _now;

  // What comes next, as soon as its figures are found.
  ShapeContent? _next;
  final _all = <ShapeContent>{};

  /// How many shapes are still held.
  @visibleForTesting
  int get kept => _all.length;

  /// The flow, at rest while it finds its ways, then on its way from [anchor].
  ShapeFlow? get flow => _flow;
  ShapeFlow? _flow;
  bool _matching = false;

  /// Only a flow that has set out can be drawn in place of the old picture.
  ShapeFlow? get moving => _matching ? null : _flow;

  /// What fades, or stays while something fades.
  List<ShapeVeil> get veils => _veils;
  List<ShapeVeil> _veils = const [];

  /// Where in its width a shape stays as that changes, from 0 to 1.
  double get anchor => _anchor;
  double _anchor = .5;

  /// How large its room is. What stands beside it moves along with it.
  Size get size => _size;
  Size _size = Size.zero, _was = Size.zero;
  double _wider = 0, _higher = 0;

  /// Whether nothing moves.
  bool get isAtRest => _flow == null && _veils.isEmpty && _next == null;

  double _since = 1, _run = 0, _waited = 0;
  double? _time;
  Curve _curve = Curves.easeInOut;
  VoidCallback? _later, _late;

  // How long a flow takes on its springs, and a fade, in seconds.
  static const _flows = .74, _fades = .5;

  // A running count can show ten new values a second.
  static const _interval = .1;

  /// Shows [next]. It comes out of what there is by [change], in [duration] along
  /// [curve] where they are given, and a flow on its springs where not.
  ///
  /// It tells nobody: whoever shows something draws it.
  void show(
    ShapeContent? next, {
    ShapeChange change = ShapeChange.none,
    Duration? duration,
    Curve? curve,
    double anchor = .5,
  }) {
    final pending = _next;
    if (pending != null) PictureReader.cancel(pending);
    if (_matching) {
      _matching = false;
      _flow = null;
    }
    if (next == null) return _jump(null, anchor);
    _all.add(next);
    final now = _now;
    final waiting = _late != null && PictureReader.onWeb;
    _next = next;
    // A muted ticker may never come to sweep it up.
    if (pending != null) _sweep();
    _later = _late = null;
    if (now == null ||
        change == ShapeChange.none ||
        duration == Duration.zero ||
        (next.em - now.em).abs() > now.em * 1e-3) {
      return _jump(next, anchor);
    }
    final time = duration == null ? null : duration.inMicroseconds / 1e6;
    // What fades goes on fading, and a flow fades as it goes on.
    if (change == ShapeChange.fade ||
        now.fadesAsOne ||
        next.fadesAsOne ||
        _veils.isNotEmpty ||
        waiting && _waited >= _interval) {
      void fade() => _fade(next, time ?? _fades, curve, anchor);
      // One that changes all the time would never be there.
      if (_veils.isNotEmpty && _since < _interval) {
        _later = fade;
      } else {
        fade();
      }
      return _start();
    }
    // Where its outline doesn't come, as in a test without real time, it fades.
    if (!waiting) _waited = 0;
    _late = () => _fade(next, time ?? _fades, curve, anchor);
    _start();
    _find(next, time, curve, anchor);
  }

  void _jump(ShapeContent? next, double anchor) {
    _ticker.stop();
    _matching = false;
    _now = next;
    _next = _flow = _later = _late = null;
    _veils = const [];
    _size = next?.size ?? Size.zero;
    _anchor = anchor;
    _wider = _higher = 0;
    _since = 1;
    _sweep();
  }

  void _begin(ShapeContent next, double? time, Curve? curve, double anchor) {
    if (_late != null) PictureReader.cancel(next);
    _now = next;
    _next = _late = null;
    _time = time;
    _curve = curve ?? Curves.easeInOut;
    _anchor = anchor;
    _was = _size;
    _since = _run = 0;
    _start();
  }

  // The flow goes on from where it is, never from the start.
  Future<void> _find(
    ShapeContent next,
    double? time,
    Curve? curve,
    double anchor,
  ) async {
    bool isWanted() => !_isDisposed && identical(next, _next);
    try {
      final now = _now!;
      final both = await Future.wait([
        if (_flow == null) now.figures(anchor, next),
        next.figures(anchor, next),
      ], eagerError: true);
      if (!isWanted()) return;
      // The pictures have come. Even a long text can take its turns.
      _late = null;
      final to = both.last, places = both.length == 2 ? both.first : null;
      // One that changes all the time isn't paired anew for each frame.
      while (isWanted() && _flow != null && _since < _interval) {
        await SchedulerBinding.instance.endOfFrame;
      }
      await Turns.room(isWanted);
      if (!isWanted()) return;
      final moving = _flow;
      final pairs = Turns.run(() => pairParts(now.parts, next.parts));
      if (!ShapeFlow.canPair(
        places,
        to,
        moving,
        becomes: Turns.hasFrames ? pairs : null,
      )) {
        return _fade(next, time ?? _fades, curve, anchor);
      }
      if (moving == null && places == null) {
        // The last tick drew the shape before this one.
        _jump(next, anchor);
        return notifyListeners();
      }
      final flow = _flow ??= ShapeFlow(now.em)..put(places!);
      if (moving == null && Turns.hasFrames) {
        _matching = true;
        await Turns.each(flow.turns(to, pairs), isWanted);
        if (!isWanted()) return;
        _matching = false;
      } else {
        Turns.run(() => flow.aim(to, pairs));
      }
      _begin(next, time, curve, anchor);
    } on PictureSkipped {
      if (isWanted()) _fade(next, time ?? _fades, curve, anchor);
    } on Object catch (fault, stack) {
      if (!isWanted()) return;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: fault,
          stack: stack,
          library: 'liquid_glass_design_ui',
          context: ErrorDescription('while looking for the outline of a shape'),
        ),
      );
      _jump(next, anchor);
      notifyListeners();
    }
  }

  void _fade(ShapeContent next, double time, Curve? curve, double anchor) {
    final now = _now!, before = _veils, flow = _flow;
    ShapeVeil veil(
      ShapeContent content,
      Map<int, Offset> parts,
      double from,
      double to, [
      ShapeFlow? flow,
    ]) => ShapeVeil._(
      content,
      parts,
      from: from,
      to: to,
      time: time,
      curve: curve ?? Curves.easeInOut,
      flow: flow,
    );

    // What is seen of it now, whatever it was on its way to.
    final seen = [
      if (before.isEmpty && flow == null)
        (1.0, {for (var i = 0; i < now.parts.length; i++) i: Offset.zero})
      else
        for (final one in before)
          if (one.to == 1)
            (
              one.strength,
              Map.fromEntries(one.places.map((p) => MapEntry(p.$1, p.$2))),
            ),
    ];
    final same = <int, int>{};
    if (flow == null &&
        !now.fadesAsOne &&
        !next.fadesAsOne &&
        now.isAlike(next)) {
      for (final (i, k) in pairParts(now.parts, next.parts).indexed) {
        if (k != null &&
            now.parts[i] == next.parts[k] &&
            now.parts[i].trim().isNotEmpty) {
          same[i] = k;
        }
      }
    }
    final aside = anchor * (next.size.width - now.size.width);
    final left = {for (var k = 0; k < next.parts.length; k++) k}
      ..removeAll(same.values);
    _veils = [
      for (final one in before)
        if (one.to == 0) one,
      if (flow != null) veil(now, const {}, 1, 0, flow),
      for (final (strength, parts) in seen) ...[
        if (parts.keys.any((i) => !same.containsKey(i)))
          veil(
            now,
            {
              for (final MapEntry(:key, :value) in parts.entries)
                if (!same.containsKey(key)) key: value,
            },
            strength,
            0,
          ),
        if (parts.keys.any(same.containsKey))
          veil(
            next,
            {
              for (final MapEntry(key: i, value: off) in parts.entries)
                if (same[i] case final k?)
                  k:
                      off +
                      Offset(aside, 0) +
                      now.rooms[i].topLeft -
                      next.rooms[k].topLeft,
            },
            strength,
            1,
          ),
      ],
      if (left.isNotEmpty)
        veil(next, {for (final k in left) k: Offset.zero}, 0, 1),
    ];
    _flow = null;
    _begin(next, time, curve, anchor);
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .034);
    final begins = _last == Duration.zero;
    _last = now;
    if (begins) return;
    _since += dt;
    if (_later case final later? when _since >= _interval) {
      _later = null;
      later();
    }
    _waited += dt;
    if (_late case final late? when _waited >= 1) late();
    // The old picture stands until all the lines can set out together.
    if (_next != null && moving == null && _veils.isEmpty) return;
    final time = _time, content = _now!;
    // Along a curve, a flow goes as far as its springs take it in that share of
    // their time.
    final before = _run;
    _run = time == null ? 1 : math.min(_run + dt / time, 1);
    if (_flow case final flow?) {
      final go = time == null || before == 1
          ? dt
          : (_curve.transform(_run) - _curve.transform(before)) * _flows;
      if (go > 0) flow.step(go);
      // In a time of its own it is there when that is over; what its springs had left isn't to be seen.
      if (_run == 1 && (time != null || flow.isSettled)) _flow = null;
    }
    for (final veil in _veils) {
      veil._at = math.min(veil._at + dt / veil.time, 1);
      veil.flow?.step(dt);
    }
    _veils = [
      for (final veil in _veils)
        if (veil._at < 1 || veil.to == 1) veil,
    ];
    if (_veils.every((veil) => veil._at == 1)) _veils = const [];
    _grow(content.size, dt);
    if (isAtRest && _size == content.size) _ticker.stop();
    _sweep();
    notifyListeners();
  }

  void _grow(Size to, double dt) {
    if (_time != null) {
      _size = _run == 1
          ? to
          : Size.lerp(_was, to, _curve.transform(_run).clamp(0, 1))!;
      return;
    }
    var Size(:width, :height) = _size;
    for (var i = 0; i < 4; i++) {
      _wider += ((to.width - width) * 190 - _wider * 27) * dt / 4;
      _higher += ((to.height - height) * 190 - _higher * 27) * dt / 4;
      width += _wider * dt / 4;
      height += _higher * dt / 4;
    }
    final isThere =
        (to.width - width).abs() < .05 &&
        (to.height - height).abs() < .05 &&
        _wider.abs() < 1 &&
        _higher.abs() < 1;
    if (isThere) _wider = _higher = 0;
    _size = isThere ? to : Size(math.max(width, 0), math.max(height, 0));
  }

  // Lets go of what is no longer shown.
  void _sweep() {
    _all.removeWhere((one) {
      if (one == _now ||
          one == _next ||
          _veils.any((veil) => veil.content == one)) {
        return false;
      }
      one.dispose();
      return true;
    });
  }

  var _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    if (_next case final pending?) PictureReader.cancel(pending);
    _ticker.dispose();
    for (final one in _all) {
      one.dispose();
    }
    super.dispose();
  }
}
