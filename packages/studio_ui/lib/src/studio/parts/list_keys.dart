// The keys of an open list (a select's, a menu's): a row the keyboard moves to
// scrolls into the list's view, and a typed letter goes to the next row it
// starts.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Scrolls a row into view when one of [nodes] gets the focus.
void studioKeepInView(List<FocusNode> nodes) {
  for (final node in nodes) {
    node.addListener(() => _show(node));
  }
}

void _show(FocusNode node) {
  final context = node.context;
  if (!node.hasPrimaryFocus || context == null || !context.mounted) return;
  // Just far enough: down to a row below the view, up to one above it.
  Scrollable.ensureVisible(
    context,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  );
  Scrollable.ensureVisible(
    context,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  );
}

/// Moves the focus to the next row that begins with the typed letter.
class StudioTypeAhead extends StatelessWidget {
  /// Finds the rows of [child] by typing.
  const StudioTypeAhead({
    super.key,
    required this.labels,
    required this.nodes,
    required this.child,
  }) : assert(labels.length == nodes.length);

  /// The texts of the rows, in order.
  final List<String> labels;

  /// The focus nodes of the rows; null for one that can't have the focus.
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
