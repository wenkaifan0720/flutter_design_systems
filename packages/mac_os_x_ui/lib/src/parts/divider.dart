import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../paint/canvas.dart';
import '../theme/theme.dart';

/// A line between two groups of controls.
///
/// ```dart
/// const MacOsXDivider()
/// ```
///
/// {@category Containers}
class MacOsXDivider extends StatelessWidget {
  /// A line along [axis].
  const MacOsXDivider({super.key, this.axis = Axis.horizontal});

  /// Its direction: [Axis.horizontal] is as wide as the space it gets, and
  /// [Axis.vertical] as high.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final line = MacOsXTheme.of(context).colors.separator;
    final across = axis == Axis.horizontal;
    return MacOsXPaint(
      painter: (canvas) =>
          canvas.rect(0, 0, canvas.size.width, canvas.size.height, line),
      child: across
          ? const SizedBox(width: double.infinity, height: 1)
          : const SizedBox(width: 1, height: double.infinity),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal),
    );
  }
}
