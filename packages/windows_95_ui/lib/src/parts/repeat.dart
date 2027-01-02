import 'dart:async';

import 'package:flutter/widgets.dart';

/// Calls [onStep] as it is pressed, and again and again while it is held.
class Win95Repeat extends StatefulWidget {
  /// Waits for [first] before the second call, and for [next] before each other.
  const Win95Repeat({
    super.key,
    required this.onStep,
    required this.first,
    required this.next,
    required this.builder,
    this.mouseCursor,
  });

  /// What a press does; null disables it.
  final VoidCallback? onStep;

  /// How long it is held before it goes on.
  final Duration first;

  /// The time between two calls then.
  final Duration next;

  /// Builds the button in the states it has.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// The mouse cursor over it.
  final MouseCursor? mouseCursor;

  @override
  State<Win95Repeat> createState() => _Win95RepeatState();
}

class _Win95RepeatState extends State<Win95Repeat> {
  Timer? _timer;
  bool _pressed = false;

  @override
  void didUpdateWidget(Win95Repeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onStep == null) _stop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _press() {
    if (widget.onStep == null) return;
    setState(() => _pressed = true);
    widget.onStep!();
    _timer?.cancel();
    _timer = Timer(widget.first, () {
      widget.onStep?.call();
      _timer = Timer.periodic(widget.next, (_) => widget.onStep?.call());
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _pressed = false;
  }

  // Nobody presses a button that is switched off, or one that a scroll view took
  // the finger from.
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.mouseCursor ?? MouseCursor.defer,
    child: GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _press(),
      onTapUp: (_) => setState(_stop),
      onTapCancel: () => setState(_stop),
      child: widget.builder(context, {
        if (widget.onStep == null) WidgetState.disabled,
        if (_pressed) WidgetState.pressed,
      }),
    ),
  );
}
