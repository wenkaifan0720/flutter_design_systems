import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A number whose digits turn like a mileage counter when it changes.
///
/// ```dart
/// Win95Counter(value: hours, format: (value) => '$value h')
/// ```
///
/// {@category Status}
class Win95Counter extends StatelessWidget {
  /// Creates a counter that shows [value].
  const Win95Counter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit.
  final String Function(num value)? format;

  /// The type of the digits, over that of the text around them.
  final TextStyle? textStyle;

  /// How it differs from the theme's [Win95ThemeData.counterStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          Win95Theme.of(context).counterStyle?.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 250)),
      transitionBuilder: (context, details, isUp, child) => ClipRect(
        child: AnimatedBuilder(
          animation: details.presence,
          builder: (context, digit) {
            final way = 1 - details.presence.value.clamp(0.0, 1.0);
            final down = details.isLeaving != isUp;
            final y = grid.round(details.room.height * way) * grid.unit;
            return Transform.translate(
              offset: Offset(0, down ? y : -y),
              child: digit,
            );
          },
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
