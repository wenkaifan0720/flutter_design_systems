import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'bevel_button.dart';
import 'icon_button.dart';
import 'joint.dart';

/// Bevel buttons that belong together, joined in a row.
///
/// The [children] are [MacOs9BevelButton]s and [MacOs9IconButton]s.
///
/// ```dart
/// MacOs9ButtonGroup(
///   semanticLabel: 'Zoom',
///   children: [
///     MacOs9BevelButton(onPressed: smaller, child: const Text('Smaller')),
///     MacOs9BevelButton(onPressed: larger, child: const Text('Larger')),
///   ],
/// )
/// ```
///
/// {@category Buttons}
class MacOs9ButtonGroup extends StatelessWidget {
  /// Joins [children] in a row.
  const MacOs9ButtonGroup({
    super.key,
    required this.children,
    this.semanticLabel,
  });

  /// The buttons, from the start to the end.
  final List<Widget> children;

  /// What the buttons are for, for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: MacOs9JoinedRow(
      children: [
        for (final (i, child) in children.indexed)
          MacOs9JointScope(
            joint: MacOs9Joint.at(i, children.length),
            child: child,
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}
