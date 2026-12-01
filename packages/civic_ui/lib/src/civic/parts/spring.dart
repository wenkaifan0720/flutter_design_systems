import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Builds [builder] with a value that follows [value] on the theme's motion
/// token for [role] ([CivicThemeData.motion]), or on [motion] when given, so
/// a state change (a press, a focus, a check) moves continuously and never
/// snaps. [effects] runs it as an effect (a colour, an opacity), which
/// Reduce Motion shortens to a quick fade; otherwise it is a move, which
/// Reduce Motion critically damps.
class CivicSpringValue extends StatefulWidget {
  /// Follows [value] on the theme's motion token for [role], or on [motion].
  const CivicSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.role = CivicMotionRole.state,
    this.motion,
    this.effects = false,
    this.child,
  });

  /// Where the value is going.
  final double value;

  /// Which of the theme's motion tokens it goes on.
  final CivicMotionRole role;

  /// The token it goes on, over the theme's for [role]: a part's style's
  /// `motion`.
  final RawMotion? motion;

  /// Whether this is a colour or opacity change rather than a move.
  final bool effects;

  /// Builds with the value as it moves.
  final ValueWidgetBuilder<double> builder;

  /// Passed through to [builder].
  final Widget? child;

  @override
  State<CivicSpringValue> createState() => _CivicSpringValueState();
}

class _CivicSpringValueState extends State<CivicSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(CivicSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final motion = widget.motion ?? context.civicTheme.motion.of(widget.role);
      motion.drive(
        _controller,
        widget.value,
        mode: RawMotionScope.of(context),
        effects: widget.effects,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
    child: widget.child,
  );
}
