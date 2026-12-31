// A number that moves to its new value on a spring: a thumb sliding, a
// fill growing. At once under Reduce Motion.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds [builder] with a number that moves to [value]. With Reduce Motion it
/// is there at once.
class SketchSpringValue extends StatefulWidget {
  /// A number that moves to [value].
  const SketchSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.spring = (dampingRatio: 1, stiffness: 1600),
    this.follows = false,
    this.child,
  });

  /// The number to move to.
  final double value;

  /// The spring.
  final ({double dampingRatio, double stiffness}) spring;

  /// Whether it is at [value] at once, as for a thumb under a finger.
  final bool follows;

  /// Builds the widget for the current number.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// A widget that [builder] gets; it isn't built again as the number moves.
  final Widget? child;

  @override
  State<SketchSpringValue> createState() => _SketchSpringValueState();
}

class _SketchSpringValueState extends State<SketchSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(SketchSpringValue old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    if (widget.follows || rawReduceMotionOf(context)) {
      _t.value = widget.value;
      return;
    }
    _t.springTo(
      widget.value,
      rawSpring(
        dampingRatio: widget.spring.dampingRatio,
        stiffness: widget.spring.stiffness,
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
