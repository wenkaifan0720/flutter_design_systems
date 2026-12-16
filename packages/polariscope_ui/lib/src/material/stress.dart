import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A full press on a key, a plate or an item (a card, a menu's row, a
/// calendar's day, a chart): the resting mouse's load ([kPolariscopeHover])
/// risen to its full force, its field and core the same, where the pointer
/// went down and following it through a drag.
const double kPolariscopePress = 1.25;

/// A mouse resting on any plastic, key, plate or item, in units of a full
/// press ([kPolariscopePress]): a light load at the pointer that follows it.
const double kPolariscopeHover = 0.15;

/// A contact load on a part: a point pressed into the plastic.
///
/// [force] is in units of a full press (1.0); the colours it shows depend on
/// the theme's effects ([PolariscopeEffects.orders]). [core] is the radius,
/// in logical pixels, over which the load spreads; the field reaches about
/// six cores; a [tip]'s, a fingertip's, keeps to about two and ends crisply,
/// so even a light one reads as rings of colour.
@immutable
class PolariscopeLoad {
  /// A load at [position] (the part's own coordinates).
  const PolariscopeLoad(
    this.position,
    this.force,
    this.core, {
    this.tip = false,
  });

  /// Where it presses, in the part's coordinates.
  final Offset position;

  /// How hard, 1.0 a full press.
  final double force;

  /// The radius it spreads over, in logical pixels.
  final double core;

  /// Whether it is a pointer's: compact, its field ending steeply 1.6 cores
  /// out rather than fading over six. A tip relaxes by drawing its field
  /// back into the pointer ([core] shrinks), never by weakening.
  final bool tip;

  /// The same load at [offset] further.
  PolariscopeLoad shift(Offset offset) =>
      PolariscopeLoad(position + offset, force, core, tip: tip);

  /// How much of a press is felt under [box], 0 to 1: none of a hover's soft
  /// load, all of a press at or beside it, less the further off it lies.
  double pressUnder(Rect box) {
    final hard =
        ((force.abs() - kPolariscopeHover) /
                (kPolariscopePress - kPolariscopeHover))
            .clamp(0.0, 1.0) *
        (tip ? (core / 6).clamp(0.0, 1.0) : 1.0);
    if (hard == 0) return 0;
    final away = Offset(
      math.max(0, math.max(box.left - position.dx, position.dx - box.right)),
      math.max(0, math.max(box.top - position.dy, position.dy - box.bottom)),
    ).distance;
    final t = ((away / core.abs() - 2) / 3).clamp(0.0, 1.0);
    return hard * (1 - t * t * (3 - 2 * t));
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeLoad &&
      other.position == position &&
      other.force == force &&
      other.core == core &&
      other.tip == tip;

  @override
  int get hashCode => Object.hash(position, force, core, tip);

  @override
  String toString() =>
      'PolariscopeLoad(${position.dx.toStringAsFixed(1)}, '
      '${position.dy.toStringAsFixed(1)}, ${force.toStringAsFixed(2)})';
}

class _Live {
  _Live(this.position, double core, this.target, this.tip)
    : coreTarget = core,
      core = tip ? 0.0 : core,
      force = tip ? target : 0.0;

  Offset position;

  /// The core now: a tip's grows from the pointer and draws back into it.
  double core;
  double coreTarget;
  bool tip;
  double force;
  double target;
}

/// The loads on one part and how far the focus tint has slid in, easing
/// toward their targets.
///
/// A load rises in about 100 ms and relaxes in about 250 ms; the focus tint slides
/// in about 150 ms. A ticker runs only while something moves: a part at
/// rest costs no frames. With [reduceMotion] every change is immediate and
/// the load still shows.
class PolariscopeStress extends ChangeNotifier {
  /// A controller animated by [vsync].
  PolariscopeStress({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  final Map<Object, _Live> _loads = <Object, _Live>{};
  Duration _last = Duration.zero;
  double _focus = 0;
  double _focusTarget = 0;
  Rect? _focusBox;

  /// Rise and relaxation time constants, in milliseconds.
  static const double riseMs = 45;

  /// See [riseMs].
  static const double relaxMs = 85;

  /// The focus tint's time constant, in milliseconds.
  static const double focusMs = 60;

  /// Whether changes skip their animation.
  bool get reduceMotion => _reduceMotion;
  bool _reduceMotion = false;
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    if (value) _settle();
  }

  /// The loads now, strongest first.
  List<PolariscopeLoad> get loads {
    final out = <PolariscopeLoad>[
      for (final l in _loads.values)
        if (l.force > 0.004 && (!l.tip || l.core >= 0.6))
          PolariscopeLoad(l.position, l.force, l.core, tip: l.tip),
    ]..sort((a, b) => b.force.compareTo(a.force));
    return out;
  }

  /// How far the strongest load has come in, 0 to 1: a pointer's field as it
  /// spreads and draws back, or the focus tint as it slides.
  double get presence {
    var most = _focus;
    for (final l in _loads.values) {
      most = math.max(
        most,
        l.tip
            ? l.core / math.max(l.coreTarget, 0.6)
            : l.force / kPolariscopeHover,
      );
    }
    return most.clamp(0.0, 1.0);
  }

  /// How far the focus tint has slid in: 0 at rest, 1 with focus shown.
  double get focus => _focus;

  /// The box the focus jig holds inside a one-piece part (a segment, a tab),
  /// or null for the whole part.
  Rect? get focusBox => _focusBox;

  /// Whether the focused item is printed: its words are on the ink, so the
  /// clear plastic round it carries none.
  bool get focusInked => _focusInked;
  bool _focusInked = false;
  set focusInked(bool value) {
    if (value == _focusInked) return;
    _focusInked = value;
    notifyListeners();
  }

  /// Whether anything is still easing.
  bool get isMoving => _ticker.isActive;

  /// Puts load [id] at [position] and eases its force to [force]; a [tip]
  /// is a pointer's ([PolariscopeLoad.tip]).
  void press(
    Object id,
    Offset position, {
    required double force,
    required double core,
    bool tip = false,
  }) {
    final live = _loads[id];
    if (live == null) {
      _loads[id] = _Live(position, core, force, tip);
    } else {
      if (live.tip != tip || !tip) live.core = core;
      live
        ..position = position
        ..coreTarget = core
        ..tip = tip
        ..target = force;
    }
    _changed();
  }

  /// Moves load [id], if it is held.
  void move(Object id, Offset position) {
    final live = _loads[id];
    if (live == null || live.position == position) return;
    live.position = position;
    notifyListeners();
  }

  /// Puts load [id] at [position] without telling the listeners: for a
  /// surface placing a pointer's load as it paints ([beforePaint]).
  void place(Object id, Offset position) {
    _loads[id]?.position = position;
  }

  /// Called by a surface painting these loads, just before it reads them:
  /// the part places a pointer's load there, after layout has moved it.
  VoidCallback? beforePaint;

  /// Lets load [id] relax.
  void release(Object id) {
    final live = _loads[id];
    if (live == null || live.target == 0) return;
    live.target = 0;
    _changed();
  }

  /// Lets every load relax.
  void releaseAll() {
    var any = false;
    for (final l in _loads.values) {
      if (l.target != 0) {
        l.target = 0;
        any = true;
      }
    }
    if (any) _changed();
  }

  /// Whether load [id] is held (its target is above zero).
  bool holds(Object id) => (_loads[id]?.target ?? 0) > 0;

  /// Slides the focus tint in ([on]) or out, over [box] (null: the whole
  /// part).
  void setFocus(bool on, {Rect? box}) {
    final target = on ? 1.0 : 0.0;
    final boxChanged = on && box != _focusBox;
    if (on) _focusBox = box;
    if (target == _focusTarget && !boxChanged) return;
    _focusTarget = target;
    _changed();
  }

  void _changed() {
    if (_reduceMotion) {
      _settle();
      return;
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    notifyListeners();
  }

  void _settle() {
    _loads.removeWhere((_, l) => l.target == 0);
    for (final l in _loads.values) {
      l.force = l.target;
      l.core = l.coreTarget;
    }
    _focus = _focusTarget;
    if (_focus == 0) _focusBox = null;
    if (_ticker.isActive) _ticker.stop();
    notifyListeners();
  }

  void _tick(Duration elapsed) {
    // The first tick counts one frame, as slow as the app's animations run.
    final dt = _last == Duration.zero
        ? 16.0 / timeDilation
        : math.min(64.0, (elapsed - _last).inMicroseconds / 1000);
    _last = elapsed;
    var moving = false;
    _loads.removeWhere((_, l) {
      if (l.tip) {
        // A fingertip's field reaches out from the pointer and draws back
        // into it: it never weakens through the first order's glow. Held,
        // its force eases between a hover and a press.
        final held = l.target > 0;
        final goal = held ? l.coreTarget : 0.0;
        final nc =
            l.core +
            (goal - l.core) *
                (1 - math.exp(-dt / (goal > l.core ? riseMs : relaxMs)));
        if ((nc - goal).abs() > 0.05) {
          moving = true;
          l.core = nc;
        } else {
          l.core = goal;
        }
        if (held) {
          final tf = l.target > l.force ? riseMs : relaxMs;
          final nf = l.force + (l.target - l.force) * (1 - math.exp(-dt / tf));
          if ((nf - l.target).abs() > 0.002) {
            moving = true;
            l.force = nf;
          } else {
            l.force = l.target;
          }
        }
        return !held && l.core < 0.6;
      }
      final tau = l.target > l.force ? riseMs : relaxMs;
      final next = l.force + (l.target - l.force) * (1 - math.exp(-dt / tau));
      if ((next - l.target).abs() > 0.002) {
        moving = true;
        l.force = next;
      } else {
        l.force = l.target;
      }
      return l.target == 0 && l.force < 0.03;
    });
    final nf = _focus + (_focusTarget - _focus) * (1 - math.exp(-dt / focusMs));
    if ((nf - _focusTarget).abs() > 0.003) {
      moving = true;
      _focus = nf;
    } else {
      _focus = _focusTarget;
      if (_focus == 0) _focusBox = null;
    }
    if (!moving) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
