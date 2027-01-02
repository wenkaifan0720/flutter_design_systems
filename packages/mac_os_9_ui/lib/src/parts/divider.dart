import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'window_scope.dart';

/// A line between two parts of a window.
///
/// ```dart
/// const MacOs9Divider()
/// ```
///
/// {@category Windows}
class MacOs9Divider extends StatelessWidget {
  /// A line in the direction of [axis].
  const MacOs9Divider({super.key, this.axis = Axis.horizontal});

  /// Its direction: [Axis.horizontal] is as wide as the space it gets, and
  /// [Axis.vertical] as high.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final s = MacOs9Theme.of(context).colors.shades;
    final across = axis == Axis.horizontal;
    final isActive = MacOs9WindowScope.isActiveOf(context);
    return MacOs9Paint(
      minSize: across ? (0, 2) : (2, 0),
      painter: (canvas) {
        final length = (across ? canvas.width : canvas.height) - 1;
        across
            ? canvas.rect(0, 0, length, 1, s[8])
            : canvas.rect(0, 0, 1, length, s[8]);
        if (!isActive) return;
        across
            ? canvas.rect(1, 1, length, 1, s[15])
            : canvas.rect(1, 1, 1, length, s[15]);
      },
      child: SizedBox(
        width: across ? double.infinity : null,
        height: across ? null : double.infinity,
      ),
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
