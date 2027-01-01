/// Typing in an open list: a letter goes to the next row that starts with it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Lets the user type in a list to go to a row: [labels] are the texts of the
/// rows and [nodes] their focus nodes.
class BrutalTypeAhead extends StatelessWidget {
  /// Typing for the rows in [child].
  const BrutalTypeAhead({
    super.key,
    required this.labels,
    required this.nodes,
    required this.child,
  }) : assert(labels.length == nodes.length);

  /// The texts of the rows, from the top.
  final List<String> labels;

  /// The focus nodes of the rows, from the top; null for a disabled row.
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
