import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Buttons that belong together, in a row without room between them.
///
/// ```dart
/// Win95ButtonGroup(
///   semanticLabel: 'Zoom',
///   children: [
///     Win95Button(onPressed: smaller, child: const Text('Smaller')),
///     Win95Button(onPressed: larger, child: const Text('Larger')),
///   ],
/// )
/// ```
///
/// {@category Buttons}
class Win95ButtonGroup extends StatelessWidget {
  /// Joins [children] in a row.
  const Win95ButtonGroup({
    super.key,
    required this.children,
    this.semanticLabel,
  });

  /// The buttons, from the start to the end: [Win95Button]s and
  /// [Win95IconButton]s.
  final List<Widget> children;

  /// What the buttons are for, for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final child in children) Flexible(child: child)],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
