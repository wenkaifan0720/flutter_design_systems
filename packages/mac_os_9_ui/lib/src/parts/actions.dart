import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';

/// The buttons at the bottom of a dialog or a sheet: [actions] at the end, and
/// [leading] at the start.
class MacOs9Actions extends StatelessWidget {
  /// Puts [actions] in a row, with [gap] pixels between two of them.
  const MacOs9Actions(
    this.actions, {
    super.key,
    this.leading = const [],
    required this.gap,
  });

  /// The buttons that close it, the default one last.
  final List<Widget> actions;

  /// What stands at the other side.
  final List<Widget> leading;

  /// The room between two buttons, in pixels.
  final int gap;

  @override
  Widget build(BuildContext context) {
    final gap = MacOs9Grid.of(context).size(this.gap);
    Widget row(List<Widget> buttons, WrapAlignment alignment) => RawWrap(
      alignment: alignment,
      spacing: gap,
      runSpacing: gap,
      children: buttons,
    );
    if (leading.isEmpty) return row(actions, WrapAlignment.end);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        row(leading, WrapAlignment.start),
        SizedBox(width: gap),
        Expanded(child: row(actions, WrapAlignment.end)),
      ],
    );
  }
}
