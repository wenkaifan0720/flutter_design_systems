/// Finds an option of an open list by its first letter.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The options of an open list, with their [labels] and focus [nodes].
class LacquerTypeAhead extends StatelessWidget {
  /// An open list whose options can be found by a letter.
  const LacquerTypeAhead({
    super.key,
    required this.labels,
    required this.nodes,
    required this.child,
  }) : assert(labels.length == nodes.length);

  /// The labels, from the top.
  final List<String> labels;

  /// The focus nodes, from the top; null for a disabled option.
  final List<FocusNode?> nodes;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTypeToFind(
    inMenu: true,
    labelOf: (row) {
      final i = nodes.indexOf(row);
      return i < 0 ? null : labels[i];
    },
    child: child,
  );
}
