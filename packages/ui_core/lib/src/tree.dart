/// A tree of nodes that open and close, such as folders and files.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/key_owner.dart';
import 'localizations.dart';
import 'pressable.dart';
import 'type_to_find.dart';

/// Holds the nodes of a [RawTree], and which are open and selected. You create
/// it and dispose it.
///
/// ```dart
/// RawTreeController<String>(
///   roots: const ['src'],
///   childrenOf: (node) => const [],
/// )
/// ```
///
/// {@category Data display}
class RawTreeController<T extends Object> extends ChangeNotifier {
  /// A tree of [roots], with the children that [childrenOf] returns.
  RawTreeController({
    required List<T> roots,
    required this.childrenOf,
    Iterable<T> expanded = const [],
    this.multiSelectionEnabled = false,
  }) : _roots = List.of(roots),
       _expanded = {...expanded};

  /// The children of a node; empty when it has none.
  final List<T> Function(T node) childrenOf;

  /// Whether several nodes can be selected.
  final bool multiSelectionEnabled;

  List<T> _roots;
  final Set<T> _expanded;
  final Set<T> _selected = {};
  List<RawTreeRow<T>>? _rows;

  /// The nodes at the top.
  List<T> get roots => List.unmodifiable(_roots);

  /// Replaces the nodes at the top.
  set roots(List<T> roots) {
    _roots = List.of(roots);
    refresh();
  }

  /// Reads the children of all nodes again. Call it after they have changed.
  void refresh() {
    _rows = null;
    notifyListeners();
  }

  /// Whether [node] has children.
  bool hasChildren(T node) => childrenOf(node).isNotEmpty;

  /// Whether [node] is open.
  bool isExpanded(T node) => _expanded.contains(node);

  /// Opens [node]. Does nothing when it has no children.
  void expand(T node) {
    if (hasChildren(node) && _expanded.add(node)) refresh();
  }

  /// Closes [node].
  void collapse(T node) {
    if (_expanded.remove(node)) refresh();
  }

  /// Opens [node], or closes it when it is open.
  void toggle(T node) => isExpanded(node) ? collapse(node) : expand(node);

  /// Opens every node, or only [under] and every node under it.
  void expandAll({T? under}) {
    void walk(List<T> nodes) {
      for (final n in nodes) {
        final children = childrenOf(n);
        if (children.isEmpty) continue;
        _expanded.add(n);
        walk(children);
      }
    }

    walk(under == null ? _roots : [under]);
    refresh();
  }

  /// Closes every node, or only [under] and every node under it.
  void collapseAll({T? under}) {
    void walk(T node) {
      _expanded.remove(node);
      childrenOf(node).forEach(walk);
    }

    under == null ? _expanded.clear() : walk(under);
    refresh();
  }

  /// The selected nodes.
  Set<T> get selected => Set.unmodifiable(_selected);

  /// Whether [node] is selected.
  bool isSelected(T node) => _selected.contains(node);

  /// Selects [node] in place of any other. With [multiSelectionEnabled] it adds
  /// or removes the node.
  void select(T node) {
    if (multiSelectionEnabled) {
      if (!_selected.remove(node)) _selected.add(node);
    } else {
      _selected
        ..clear()
        ..add(node);
    }
    notifyListeners();
  }

  /// The rows shown, in order: the nodes whose parents are all open.
  List<RawTreeRow<T>> get rows {
    final cached = _rows;
    if (cached != null) return cached;
    final out = <RawTreeRow<T>>[];
    void walk(List<T> nodes, int depth, T? parent) {
      for (var i = 0; i < nodes.length; i++) {
        final n = nodes[i];
        out.add(
          RawTreeRow._(
            node: n,
            depth: depth,
            parent: parent,
            position: i,
            siblingCount: nodes.length,
          ),
        );
        if (_expanded.contains(n)) walk(childrenOf(n), depth + 1, n);
      }
    }

    walk(_roots, 0, null);
    return _rows = List.unmodifiable(out);
  }
}

/// A row that a tree shows.
///
/// {@category Data display}
@immutable
class RawTreeRow<T extends Object> {
  const RawTreeRow._({
    required this.node,
    required this.depth,
    required this.parent,
    required this.position,
    required this.siblingCount,
  });

  /// The node of the row.
  final T node;

  /// How deep it is, from 0 at the top. Indent the row by it.
  final int depth;

  /// The parent of the node; null at the top.
  final T? parent;

  /// The place of the node among those with the same parent, from 0.
  final int position;

  /// How many nodes have the same parent, this one included.
  final int siblingCount;
}

/// What [RawTree.rowBuilder] gets to draw a row.
///
/// {@category Data display}
@immutable
class RawTreeItem<T extends Object> {
  /// Made by the tree.
  const RawTreeItem({
    required this.row,
    required this.hasChildren,
    required this.expanded,
    required this.selected,
    required this.states,
    required this.toggle,
  });

  /// The node and its place in the tree.
  final RawTreeRow<T> row;

  /// Whether it has children, for an arrow that opens it.
  final bool hasChildren;

  /// Whether it is open.
  final bool expanded;

  /// Whether it is selected.
  final bool selected;

  /// The row's states; [WidgetState.focused] while the keyboard is on it.
  final Set<WidgetState> states;

  /// Opens or closes it, for a press on the arrow.
  final VoidCallback toggle;
}

/// A tree of the nodes in [controller]. A press on a row selects it; it also
/// opens or closes a node with children, and calls [onActivate] for one
/// without.
///
/// Tab reaches the tree once, the arrow keys move between the rows and open and
/// close them, and a typed letter goes to the next row that starts with it, by
/// its [labelOf]. On macOS and iOS, Option with an arrow or a press opens or
/// closes a node with everything under it. The tree doesn't scroll and builds
/// every row, so put it in a scroll view.
///
/// ```dart
/// RawTree<String>(
///   controller: controller,
///   labelOf: (node) => node,
///   rowBuilder: (context, item) => Text(item.row.node),
/// )
/// ```
///
/// {@category Data display}
class RawTree<T extends Object> extends StatefulWidget {
  /// A tree with [controller].
  const RawTree({
    super.key,
    required this.controller,
    required this.rowBuilder,
    required this.labelOf,
    this.onActivate,
    this.levelHint,
    this.semanticLabel,
    this.mouseCursor,
  });

  /// Holds the nodes, and which are open and selected. You create it and
  /// dispose it.
  final RawTreeController<T> controller;

  /// The mouse cursor over a row; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor.
  final MouseCursor? mouseCursor;

  /// Builds a row. Indent it by [RawTreeRow.depth].
  final Widget Function(BuildContext context, RawTreeItem<T> item) rowBuilder;

  /// The name of a node for a screen reader.
  final String Function(T node) labelOf;

  /// Called when a node without children is pressed, such as to open a file,
  /// and for Enter on any node. Null makes Enter open and close.
  final ValueChanged<T>? onActivate;

  /// What a screen reader hears about the place of a row; null uses
  /// [RawWidgetsLocalizations.treeLevelHint].
  final String Function(int level, int position, int count)? levelHint;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<RawTree<T>> createState() => _RawTreeState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<RawTreeController<T>>('controller', controller))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawTreeItem<T> item)
        >.has('rowBuilder', rowBuilder),
      )
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<
          String Function(int level, int position, int count)
        >.has('levelHint', levelHint),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawTreeState<T extends Object> extends State<RawTree<T>> {
  final Map<T, FocusNode> _nodes = {};
  final RawTypedLetters _letters = RawTypedLetters();
  T? _current;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(RawTree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _letters.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  FocusNode _node(T node) =>
      _nodes.putIfAbsent(node, () => FocusNode(debugLabel: 'RawTree row'));

  void _focus(T node) {
    setState(() => _current = node);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[node]?.requestFocus();
    });
  }

  // On macOS and iOS Option opens and closes a node with all that is under it.
  static bool get _deep {
    final keys = HardwareKeyboard.instance;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS =>
        keys.isAltPressed && !keys.isControlPressed && !keys.isMetaPressed,
      _ => false,
    };
  }

  void _toggle(T node) {
    final c = widget.controller;
    if (!_deep) {
      c.toggle(node);
    } else if (c.isExpanded(node)) {
      c.collapseAll(under: node);
    } else {
      c.expandAll(under: node);
    }
  }

  void _press(RawTreeRow<T> row) {
    final c = widget.controller;
    setState(() => _current = row.node);
    c.select(row.node);
    if (c.hasChildren(row.node)) {
      _toggle(row.node);
    } else {
      widget.onActivate?.call(row.node);
    }
  }

  KeyEventResult _key(RawTreeRow<T> row, int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    // A text field in a row (a file's new name) keeps its keys.
    final deep = _deep;
    if (isShortcutHeld && !deep || isTextFocused) return KeyEventResult.ignored;
    final c = widget.controller;
    final rows = c.rows;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final into = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final out = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final node = row.node;
    if (deep) {
      if (key != into && key != out) return KeyEventResult.ignored;
      if (c.hasChildren(node)) {
        key == into ? c.expandAll(under: node) : c.collapseAll(under: node);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (index + 1 < rows.length) _focus(rows[index + 1].node);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      if (index > 0) _focus(rows[index - 1].node);
    } else if (key == LogicalKeyboardKey.home) {
      _focus(rows.first.node);
    } else if (key == LogicalKeyboardKey.end) {
      _focus(rows.last.node);
    } else if (key == into) {
      if (!c.hasChildren(node)) return KeyEventResult.handled;
      if (!c.isExpanded(node)) {
        c.expand(node);
      } else {
        _focus(c.rows[index + 1].node);
      }
    } else if (key == out) {
      final parent = row.parent;
      if (c.isExpanded(node)) {
        c.collapse(node);
      } else if (parent != null) {
        _focus(parent);
      }
    } else if (key == LogicalKeyboardKey.enter) {
      if (event is! KeyDownEvent) return KeyEventResult.handled;
      if (widget.onActivate != null) {
        widget.onActivate!(node);
      } else {
        c.toggle(node);
      }
    } else if (key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) c.select(node);
    } else if (event.character == '*') {
      final parent = row.parent;
      final siblings = parent == null ? c.roots : c.childrenOf(parent);
      for (final s in siblings) {
        c.expand(s);
      }
    } else if (RawTypedLetters.letterOf(event) case final letter?) {
      final to = _letters.next(letter, [
        for (final r in rows) widget.labelOf(r.node),
      ], index);
      if (to != null) _focus(rows[to].node);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final rows = c.rows;
    final shown = {for (final r in rows) r.node};
    final hidden = [
      for (final e in _nodes.entries)
        if (!shown.contains(e.key)) e,
    ];
    if (hidden.isNotEmpty) {
      for (final e in hidden) {
        _nodes.remove(e.key);
      }
      // Their rows unmount in this frame; let go of the nodes after.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final e in hidden) {
          e.value.dispose();
        }
      });
    }
    final current = _current;
    final stop = current != null && shown.contains(current)
        ? current
        : rows.isEmpty
        ? null
        : rows
              .firstWhere((r) => c.isSelected(r.node), orElse: () => rows.first)
              .node;
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final node = row.node;
      final focus = _node(node)..skipTraversal = node != stop;
      final parentCount = row.siblingCount;
      final open = c.hasChildren(node) ? c.isExpanded(node) : null;
      children.add(
        RawButton(
          key: ValueKey<Object>(node),
          focusNode: focus,
          onPressed: () => _press(row),
          mouseCursor: widget.mouseCursor,
          onKeyEvent: (n, event) => _key(row, i, event),
          selected: c.isSelected(node),
          semanticSelected: c.isSelected(node),
          expanded: open,
          semanticLabel: widget.labelOf(node),
          semanticHint:
              (widget.levelHint ??
              RawWidgetsLocalizations.of(context)
                  .treeLevelHint)(row.depth + 1, row.position + 1, parentCount),
          excludeSemantics: true,
          builder: (context, states, _) => widget.rowBuilder(
            context,
            RawTreeItem(
              row: row,
              hasChildren: c.hasChildren(node),
              expanded: c.isExpanded(node),
              selected: c.isSelected(node),
              states: states,
              toggle: () => _toggle(node),
            ),
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
