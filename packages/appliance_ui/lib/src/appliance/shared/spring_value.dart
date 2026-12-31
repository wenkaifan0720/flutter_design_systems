/// A number that moves to a new value with a spring.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds [builder] with a number that moves to [value].
class ApplianceSpringValue extends StatefulWidget {
  /// A number that moves to [value] with [spring].
  const ApplianceSpringValue({
    super.key,
    required this.value,
    required this.spring,
    required this.builder,
    this.spatial = true,
    this.follows = false,
    this.child,
  });

  /// The value to move to.
  final double value;

  /// The spring.
  final ({double dampingRatio, double stiffness}) spring;

  /// Whether it moves something, which doesn't bounce with Reduce Motion, or
  /// only changes a colour.
  final bool spatial;

  /// Whether it is at [value] at once, as while a finger pushes it.
  final bool follows;

  /// Builds the widget for the current number.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// Given to [builder].
  final Widget? child;

  @override
  State<ApplianceSpringValue> createState() => _ApplianceSpringValueState();
}

class _ApplianceSpringValueState extends State<ApplianceSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(ApplianceSpringValue old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    if (widget.follows) {
      _t.value = widget.value;
      return;
    }
    final policy = RawMotionPolicy.of(context);
    final s = widget.spring;
    _t.springTo(
      widget.value,
      widget.spatial
          ? policy.spatial(dampingRatio: s.dampingRatio, stiffness: s.stiffness)
          : policy.effects(
              dampingRatio: s.dampingRatio,
              stiffness: s.stiffness,
            ),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => widget.builder(context, _t.value, child),
  );
}
