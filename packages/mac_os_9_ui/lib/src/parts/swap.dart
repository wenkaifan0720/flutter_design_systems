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
/// MacOs9Swap<bool>(
///   value: saved,
///   builder: (context, saved) => Text(saved ? 'Saved' : 'Saving'),
/// )
/// ```
///
/// {@category Status}
class MacOs9Swap<T> extends StatelessWidget {
  /// Creates what stands for [value].
  const MacOs9Swap({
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

  /// How it differs from the theme's [MacOs9ThemeData.swapStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment ?? AlignmentDirectional.topStart,
    motion:
        style?.motion ??
        MacOs9Theme.of(context).swapStyle?.motion ??
        const RawMotion.timed(duration: Duration(milliseconds: 150)),
    transitionBuilder: (context, details, child) => details.isLeaving
        ? MacOs9Uncovered(
            presence: details.presence,
            axis: Axis.horizontal,
            fromEnd: true,
            child: child,
          )
        : MacOs9Uncovered(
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
