import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';

/// Two areas with a gap between them that the user can drag, such as a
/// [WinXpTree] beside a [WinXpTable].
///
/// ```dart
/// WinXpSplitView(
///   initialFraction: 0.3,
///   first: const Folders(),
///   second: const Files(),
/// )
/// ```
///
/// {@category Windows}
class WinXpSplitView extends StatelessWidget {
  /// [first] and [second] with a gap between.
  const WinXpSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 40,
    this.minSecond = 40,
    this.semanticLabel,
  });

  /// The area at the start or at the top.
  final Widget first;

  /// The other area.
  final Widget second;

  /// Whether the areas are side by side ([Axis.horizontal]) or one above the
  /// other.
  final Axis axis;

  /// The share of [first], from 0 to 1. Null lets it keep the share itself, from
  /// [initialFraction] on.
  final double? fraction;

  /// The share of [first] at the start, when [fraction] is null.
  final double initialFraction;

  /// Called with the new share of [first] when the user moves the gap.
  final ValueChanged<double>? onChanged;

  /// The smallest size of [first].
  final double minFirst;

  /// The smallest size of [second].
  final double minSecond;

  /// The name of the gap for a screen reader.
  final String? semanticLabel;

  // How wide the gap is, in pixels.
  static const int _gap = 4;

  @override
  Widget build(BuildContext context) {
    final grid = WinXpGrid.of(context);
    final c = WinXpTheme.of(context).colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      semanticLabel: semanticLabel,
      dividerThickness: grid.size(_gap),
      hitExtent: WinXpTheme.isTouched(context) ? 24 : grid.size(_gap),
      dividerBuilder: (context, states, _) => WinXpPaint(
        painter: (canvas) {
          canvas.rect(0, 0, canvas.width, canvas.height, c.face);
          if (states.contains(WidgetState.focused)) {
            canvas.dots(0, 0, canvas.width, canvas.height, (_, _) => c.text);
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(DoubleProperty('initialFraction', initialFraction))
      ..add(DoubleProperty('minFirst', minFirst))
      ..add(DoubleProperty('minSecond', minSecond))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
