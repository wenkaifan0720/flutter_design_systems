import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';

/// An engraved line between two groups, two pixels thick.
///
/// ```dart
/// const Win95Divider()
/// ```
///
/// {@category Windows}
class Win95Divider extends StatelessWidget {
  /// A line along [axis].
  const Win95Divider({super.key, this.axis = Axis.horizontal});

  /// Its direction: [Axis.horizontal] is as wide as the space it gets, and
  /// [Axis.vertical] as high.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final across = axis == Axis.horizontal;
    return Win95Paint(
      minSize: across ? (0, 2) : (2, 0),
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          across ? canvas.width : 1,
          across ? 1 : canvas.height,
          c.shadow,
        )
        ..rect(
          across ? 0 : 1,
          across ? 1 : 0,
          across ? canvas.width : 1,
          across ? 1 : canvas.height,
          c.light,
        ),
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
