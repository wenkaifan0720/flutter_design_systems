// A number that moves to its new value on a spring: a thumb sliding, a
// fill growing. At once under Reduce Motion.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds [builder] with a value that springs to [value].
class SketchSpringValue extends StatefulWidget {
  /// Springs to [value].
  const SketchSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.spring = (dampingRatio: 1, stiffness: 1600),
    this.child,
  });

  /// Where the value goes.
  final double value;

  /// The spring it runs on.
  final ({double dampingRatio, double stiffness}) spring;

  /// Builds with the value as it moves.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// What [builder] is given, built once.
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
    if (rawReduceMotionOf(context)) {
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
