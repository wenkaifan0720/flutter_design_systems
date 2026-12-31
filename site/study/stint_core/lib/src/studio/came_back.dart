import 'package:flutter/widgets.dart';

import 'studio.dart';

/// A row that Undo may bring back. It has the focus then: what had it, the button
/// on the notice, is gone.
class CameBack extends StatefulWidget {
  /// [child] shows [row].
  const CameBack(
    this.row, {
    super.key,
    this.inCard = false,
    required this.child,
  });

  /// What the row shows, by ID.
  final String row;

  /// Whether what takes the focus is round [child], as a board's card is.
  final bool inCard;

  /// The row.
  final Widget child;

  @override
  State<CameBack> createState() => _CameBackState();
}

class _CameBackState extends State<CameBack> {
  final _round = FocusNode(
    debugLabel: 'Came back',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    _take();
  }

  // In a list without keys the rows below it move on by one: it comes back in the
  // place of another.
  @override
  void didUpdateWidget(CameBack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _take();
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  void _take() {
    if (!context.host.takesFocus(widget.row)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (widget.inCard
              ? Focus.maybeOf(context, createDependency: false)
              : _first(_round))
          ?.requestFocus();
    });
  }

  // The outermost control: the row itself, and not a button in it.
  static FocusNode? _first(FocusNode node) {
    for (final child in node.children) {
      if (child.canRequestFocus && !child.skipTraversal) return child;
      if (_first(child) case final inside?) return inside;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => widget.inCard
      ? widget.child
      : Focus.withExternalFocusNode(
          focusNode: _round,
          includeSemantics: false,
          child: widget.child,
        );
}
