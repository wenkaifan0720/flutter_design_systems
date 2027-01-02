import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'uncovered.dart';

/// Rows that make room for a new one and close up when one goes.
///
/// ```dart
/// MacOs9AnimatedRows<Task>(
///   items: tasks,
///   keyOf: (task) => task.id,
///   itemBuilder: (context, task) => TaskRow(task),
/// )
/// ```
///
/// {@category Lists}
class MacOs9AnimatedRows<T> extends StatelessWidget {
  /// Creates a row for each of [items].
  const MacOs9AnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// What the rows are about, in order.
  final List<T> items;

  /// Builds a row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What tells an item from the others, if it isn't the item itself.
  final Object? Function(T item)? keyOf;

  /// The room between two rows.
  final double spacing;

  /// How it differs from the theme's [MacOs9ThemeData.animatedRowsStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        MacOs9Theme.of(context).animatedRowsStyle?.motion ??
        const RawMotion.timed(duration: Duration(milliseconds: 150)),
    transitionBuilder: (context, details, child) =>
        MacOs9Uncovered(presence: details.presence, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
