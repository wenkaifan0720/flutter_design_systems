// A switch's throw. Internal.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

/// Moves a switch between off (-1) and on (1) in the reading direction. A
/// change of [on] moves it slowly at first, then over the middle, where
/// [onCross] is called, and a little past its end. A sideways drag moves it by
/// hand: past the middle it calls [onChanged], short of it the switch goes
/// back. With Reduce Motion it moves at once.
class SwitchThrow extends StatefulWidget {
  /// Moves the switch that [builder] builds to [on].
  const SwitchThrow({
    super.key,
    required this.on,
    required this.onChanged,
    required this.rtl,
    required this.builder,
    this.onCross,
  });

  /// Whether the switch is on.
  final bool on;

  /// Called when a drag crosses the middle or ends with a throw; null allows no
  /// drag.
  final ValueChanged<bool>? onChanged;

  /// Whether the text runs from right to left, where a drag to the left turns
  /// it on.
  final bool rtl;

  /// Called when it crosses the middle.
  final VoidCallback? onCross;

  /// Builds the switch at its position, -1 for off to 1 for on.
  final Widget Function(BuildContext context, double lean) builder;

  @override
  State<SwitchThrow> createState() => _SwitchThrowState();
}

class _SwitchThrowState extends State<SwitchThrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this)
    ..addListener(_tick);
  late double _lean = widget.on ? 1 : -1;
  double _from = 0, _to = 0, _start = 0, _dx = 0;
  Curve _curve = const SnapCurve(0);
  bool _thrown = false;

  bool get _still => rawReduceMotionOf(context);

  @override
  void didUpdateWidget(SwitchThrow old) {
    super.didUpdateWidget(old);
    if (widget.on != old.on) {
      _go(
        widget.on ? 1 : -1,
        _thrown ? const SnapCurve(0.3) : const SnapCurve(0),
        _thrown ? 230 : 320,
      );
    } else if (widget.onChanged == null && old.onChanged != null) {
      // Turned off under the finger, it takes no more of the drag.
      _release();
    }
  }

  // Back to the side it is set to, from wherever a drag left it.
  void _release() {
    final home = widget.on ? 1.0 : -1.0;
    if (_lean != home && !_c.isAnimating) _go(home, Curves.easeOutBack, 200);
  }

  void _go(double to, Curve curve, int ms) {
    _from = _lean;
    _to = to;
    if (_still) {
      _c.stop();
      setState(() => _lean = to);
      if (_from.sign != to.sign) widget.onCross?.call();
      return;
    }
    _curve = curve;
    _c.duration = Duration(milliseconds: ms);
    unawaited(_c.forward(from: 0));
  }

  void _tick() {
    final before = _lean;
    setState(() => _lean = _from + (_to - _from) * _curve.transform(_c.value));
    if (before != 0 && before.sign != _lean.sign) {
      widget.onCross?.call();
    }
  }

  void _drag(DragUpdateDetails d) {
    if (_thrown) return;
    _dx += d.delta.dx * (widget.rtl ? -1 : 1);
    // It resists: the paddle gives a little under the finger until centre.
    final lean = _start + _dx / 16 * 0.6;
    if (lean.sign != _start.sign) {
      _thrown = true;
      _lean = 0.02 * _start.sign;
      widget.onChanged?.call(_start < 0);
      return;
    }
    _c.stop();
    setState(
      () =>
          _lean = _start < 0 ? lean.clamp(-1.0, -0.02) : lean.clamp(0.02, 1.0),
    );
  }

  void _end([DragEndDetails? details]) {
    final dx = details?.velocity.pixelsPerSecond.dx ?? 0;
    final speed = widget.rtl ? -dx : dx;
    if (!_thrown && speed.abs() > 300 && speed > 0 != widget.on) {
      widget.onChanged?.call(speed > 0);
    }
    _thrown = false;
    _release();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final can = widget.onChanged != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // The drag is the pointer's; a screen reader flips it with a tap, as
      // Material's switch.
      excludeFromSemantics: true,
      // The paddle moves from where the finger lands, so a finger throws it
      // as far as a mouse does: the slop before a drag counts.
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragStart: can
          ? (_) {
              _start = widget.on ? 1 : -1;
              _dx = 0;
              _thrown = false;
            }
          : null,
      onHorizontalDragUpdate: can ? _drag : null,
      onHorizontalDragEnd: can ? _end : null,
      onHorizontalDragCancel: can ? _end : null,
      child: widget.builder(context, _lean),
    );
  }
}

/// The movement of a switch: slow at first, fast over the middle, and a little
/// past its end. [start] skips the slow beginning, which a drag has done
/// already.
class SnapCurve extends Curve {
  /// The movement from [start].
  const SnapCurve(this.start);

  /// Where the movement starts, 0 to 1.
  final double start;

  static double _f(double t) {
    if (t < 0.3) return 0.12 * (t / 0.3) * (t / 0.3);
    if (t < 0.62) {
      final u = (t - 0.3) / 0.32;
      return 0.12 + 0.97 * (1 - (1 - u) * (1 - u));
    }
    final u = (t - 0.62) / 0.38;
    return 1.09 - 0.09 * u * u * (3 - 2 * u);
  }

  @override
  double transformInternal(double t) {
    final f0 = _f(start);
    return (_f(start + t * (1 - start)) - f0) / (1 - f0);
  }
}
