/// The time since an animation without an end has started.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds with the time since it was built first, for an animation in which
/// several things repeat, each in its own time. It rests while it is out of
/// sight.
class ExpressiveElapsed extends StatelessWidget {
  /// Builds with [builder] in every frame.
  const ExpressiveElapsed({super.key, required this.builder});

  /// Builds it for the time that has passed.
  final Widget Function(BuildContext context, Duration elapsed) builder;

  static const Duration _day = Duration(days: 1);

  @override
  Widget build(BuildContext context) => RawLoopBuilder(
    time: _day,
    builder: (context, turn, _) => builder(context, _day * turn),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Function>.has('builder', builder));
  }
}
