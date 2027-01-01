/// Moves through a list by typing.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'menu.dart';
import 'words.dart';

/// Moves the focus to the next row that begins with the typed letters.
class TermTypeAhead extends StatefulWidget {
  /// Moves through the rows in [child].
  const TermTypeAhead({super.key, required this.child});

  /// The list.
  final Widget child;

  @override
  State<TermTypeAhead> createState() => _TermTypeAheadState();
}

class _TermTypeAheadState extends State<TermTypeAhead> {
  final _node = FocusNode(
    debugLabel: 'TermTypeAhead',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _letters = RawTypedLetters(inMenu: true);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_reveal);
  }

  // The row with the focus, in view: scrolled no further than it takes, so
  // a row below comes up to the list's foot and one above down to its top.
  void _reveal() {
    final row = FocusManager.instance.primaryFocus;
    if (row == null ||
        identical(row, _node) ||
        !row.ancestors.contains(_node)) {
      return;
    }
    final context = row.context;
    if (context == null || !context.mounted) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(context, alignmentPolicy: policy);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_reveal);
    _letters.dispose();
    _node.dispose();
    super.dispose();
  }

  // The rows that take the focus, in order: what the arrows walk.
  List<FocusNode> _rows() => _node.traversalDescendants
      .where((n) => n.canRequestFocus && !n.skipTraversal)
      .toList();

  static String _words(FocusNode row) {
    final context = row.context;
    if (context == null) return '';
    String? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is TermMenuRow) {
        found = termTextOf(w.label) ?? '';
      } else if (w is Text) {
        found = w.data ?? w.textSpan?.toPlainText() ?? '';
      } else {
        e.visitChildren(visit);
      }
    }

    visit(context as Element);
    return found ?? '';
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final letter = RawTypedLetters.letterOf(event);
    if (letter == null) return KeyEventResult.ignored;
    final rows = _rows();
    final to = _letters.next(letter, [
      for (final row in rows) _words(row).trimLeft(),
    ], rows.indexWhere((row) => row.hasPrimaryFocus));
    if (to != null) rows[to].requestFocus();
    // A letter that starts no row is still the list's: it never reaches the
    // page under it.
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    onKeyEvent: _onKey,
    child: widget.child,
  );
}
