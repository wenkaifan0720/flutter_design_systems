// A switch's throw. Internal.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// A switch's throw. [on] sets its lean: -1 off to 1 on in the reading
/// direction ([rtl] mirrors a drag). A change of [on] throws it: it resists,
/// snaps over centre ([onCross]) and settles with one small
/// overshoot; with Reduce Motion it just goes. A sideways drag pushes it
/// against its spring; past centre it snaps over and [onChanged] is called;
/// short of centre, or where the change is not taken, it springs back.
class SwitchThrow extends StatefulWidget {
  /// A throw at [on], built by [builder].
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

  /// Called when a drag carries it past centre; null takes no drag.
  final ValueChanged<bool>? onChanged;

  /// Right to left: a drag toward the start turns it on.
  final bool rtl;

  /// Called as it goes over centre.
  final VoidCallback? onCross;

  /// Builds the switch at its lean, -1 off to 1 on.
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

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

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

  void _end() {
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
      onHorizontalDragEnd: can ? (_) => _end() : null,
      onHorizontalDragCancel: can ? _end : null,
      child: widget.builder(context, _lean),
    );
  }
}

/// A switch's throw: it resists, snaps over centre and settles with one
/// small overshoot. [start] skips the resisting part (a drag has done it).
class SnapCurve extends Curve {
  /// The throw from [start].
  const SnapCurve(this.start);

  /// Where the throw starts, 0 to 1.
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
