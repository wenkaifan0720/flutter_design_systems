/// The animations of presses, frames and marks.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a widget with a value that moves to [target].
class TermSpring extends StatefulWidget {
  /// Moves the value to [target] with [token].
  const TermSpring({
    super.key,
    required this.target,
    required this.token,
    required this.builder,
    this.spatial = false,
    this.focus = false,
    this.follows = false,
    this.child,
  });

  /// Where the value goes.
  final double target;

  /// The spring, by its damping and its stiffness.
  final ({double dampingRatio, double stiffness}) token;

  /// Whether something moves or changes its size, and not only its colour.
  final bool spatial;

  /// Whether it is the focus, which appears at once if the device asks for less
  /// motion.
  final bool focus;

  /// Whether it is at [target] at once, as for a knob under a finger.
  final bool follows;

  /// Builds the widget with the value.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// Given to [builder], and built only once.
  final Widget? child;

  @override
  State<TermSpring> createState() => _TermSpringState();
}

class _TermSpringState extends State<TermSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _value = AnimationController.unbounded(
    vsync: this,
    value: widget.target,
  );

  @override
  void didUpdateWidget(TermSpring oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      final policy = RawMotionPolicy.of(context);
      if (widget.follows || widget.focus && policy.reduceMotion) {
        _value.value = widget.target;
        return;
      }
      final spring = widget.spatial
          ? policy.spatial(
              dampingRatio: widget.token.dampingRatio,
              stiffness: widget.token.stiffness,
            )
          : policy.effects(
              dampingRatio: widget.token.dampingRatio,
              stiffness: widget.token.stiffness,
            );
      _value.springTo(widget.target, spring);
    }
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _value,
    builder: (context, child) => widget.builder(context, _value.value, child),
    child: widget.child,
  );
}

/// Counts up at a steady pace, as for a blinking cursor.
///
/// It stays at 0 if the device asks for less motion.
class TermStepper extends StatelessWidget {
  /// Counts while [running].
  const TermStepper({
    super.key,
    required this.period,
    required this.builder,
    this.running = true,
  });

  /// How long each step takes.
  final Duration period;

  /// Whether it counts.
  final bool running;

  /// Builds the widget with `step`.
  final Widget Function(BuildContext context, int step) builder;

  @override
  Widget build(BuildContext context) {
    if (!running || rawReduceMotionOf(context)) return builder(context, 0);
    // A round so long that the steps go on for hours.
    const steps = 1 << 20;
    return RawLoopBuilder(
      time: period * steps,
      steps: steps,
      builder: (context, turn, _) => builder(context, (turn * steps).round()),
    );
  }
}
