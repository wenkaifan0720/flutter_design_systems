import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'uncovered.dart';

/// Changes one widget for another with a quick wipe, from the start of a line
/// to its end.
///
/// ```dart
/// Win95Swap<bool>(
///   value: saved,
///   builder: (context, saved) => Text(saved ? 'Saved' : 'Saving'),
/// )
/// ```
///
/// {@category Status}
class Win95Swap<T> extends StatelessWidget {
  /// Creates what stands for [value].
  const Win95Swap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What [builder] shows. It wipes when this changes.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the two stand while they change, if one is larger.
  final AlignmentGeometry? alignment;

  /// How it differs from the theme's [Win95ThemeData.swapStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        Win95Theme.of(context).swapStyle?.motion ??
        const RawMotion.timed(duration: Duration(milliseconds: 150)),
    transitionBuilder: (context, details, child) => details.isLeaving
        ? Win95Uncovered(
            presence: details.presence,
            axis: Axis.horizontal,
            fromEnd: true,
            child: child,
          )
        : Win95Uncovered(
            presence: details.presence,
            axis: Axis.horizontal,
            child: child,
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
