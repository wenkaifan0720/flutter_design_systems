/// A tree of nodes that open and close, such as folders and files.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'drag_area.dart';
import 'haptics.dart';
import 'internal/drag_page.dart';
import 'internal/dragging.dart';
import 'internal/key_owner.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'type_to_find.dart';
import 'web_semantics_actions.dart';

/// Holds the nodes of a [RawTree], and which are open and selected. You create
/// it and dispose it, and listen to it to hear of what the user opens and
/// selects.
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
    this.hasChildrenToLoad,
    this.loadChildren,
    Iterable<T> expanded = const [],
    Iterable<T> selected = const [],
    this.multiSelectionEnabled = false,
    this.selectsDescendants = false,
  }) : assert(
         !selectsDescendants || multiSelectionEnabled,
         'selectsDescendants needs multiSelectionEnabled.',
       ),
       assert(
         (hasChildrenToLoad == null) == (loadChildren == null),
         'hasChildrenToLoad and loadChildren belong together.',
       ),
       _roots = List.of(roots),
       _expanded = {...expanded} {
    _put(selected);
    _expanded.toList().forEach(_load);
  }

  /// The children of a node; empty when it has none.
  final List<T> Function(T node) childrenOf;

  /// Whether a node has children that [childrenOf] doesn't know yet, such as a
  /// folder on a server. It can be opened then, and [loadChildren] gets them.
  final bool Function(T node)? hasChildrenToLoad;

  /// Gets the children of a node that the user opens for the first time. Keep them
  /// where [childrenOf] and [hasChildrenToLoad] find them.
  ///
  /// The node closes again if there are none, or if this fails. Catch the error
  /// here to show it.
  ///
  /// ```dart
  /// RawTreeController<String>(
  ///   roots: const ['Photos'],
  ///   childrenOf: (folder) => files[folder] ?? const [],
  ///   hasChildrenToLoad: (folder) => !files.containsKey(folder),
  ///   loadChildren: (folder) async => files[folder] = await list(folder),
  /// )
  /// ```
  final Future<void> Function(T node)? loadChildren;

  /// Whether several nodes can be selected.
  final bool multiSelectionEnabled;

  /// Whether a node is selected with everything under it, as in a tree with check
  /// boxes: one is selected while all its children are, and [isPartlySelected]
  /// while only some are. What is added under a selected node is selected too.
  final bool selectsDescendants;

  List<T> _roots;
  final Set<T> _expanded;
  final Set<T> _selected = {}, _partly = {}, _loading = {};
  bool _disposed = false;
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
    _spread();
    _changed();
  }

  void _changed() {
    _rows = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Whether [node] has children, also if they are still to load.
  bool hasChildren(T node) => childrenOf(node).isNotEmpty || _isToLoad(node);

  bool _isToLoad(T node) => hasChildrenToLoad?.call(node) ?? false;

  /// Whether the children of [node] are on their way ([loadChildren]).
  bool isLoading(T node) => _loading.contains(node);

  Future<void> _load(T node) async {
    if (!_isToLoad(node) || !_loading.add(node)) return;
    try {
      await loadChildren!(node);
    } finally {
      _loading.remove(node);
      if (!_disposed) {
        if (childrenOf(node).isEmpty) _expanded.remove(node);
        refresh();
      }
    }
  }

  /// The nodes that are open, also those in a closed one.
  Set<T> get expanded => Set.unmodifiable(_expanded);

  /// Opens these nodes and closes all others.
  set expanded(Set<T> nodes) {
    final opened = nodes.difference(_expanded);
    _expanded
      ..clear()
      ..addAll(nodes);
    opened.forEach(_load);
    _changed();
  }

  /// Whether [node] is open.
  bool isExpanded(T node) => _expanded.contains(node);

  /// Opens [node]. Does nothing when it has no children.
  void expand(T node) {
    if (!hasChildren(node) || !_expanded.add(node)) return;
    _load(node);
    _changed();
  }

  /// Closes [node].
  void collapse(T node) {
    if (_expanded.remove(node)) _changed();
  }

  /// Opens [node], or closes it when it is open.
  void toggle(T node) => isExpanded(node) ? collapse(node) : expand(node);

  /// Opens every node, or only [under] and every node under it. Of the nodes with
  /// children to load it opens only [under].
  void expandAll({T? under}) {
    if (under != null && childrenOf(under).isEmpty) return expand(under);

    void walk(List<T> nodes) {
      for (final n in nodes) {
        final children = childrenOf(n);
        if (children.isEmpty) continue;
        _expanded.add(n);
        walk(children);
      }
    }

    walk(under == null ? _roots : [under]);
    _changed();
  }

  /// Closes every node, or only [under] and every node under it.
  void collapseAll({T? under}) {
    void walk(T node) {
      _expanded.remove(node);
      childrenOf(node).forEach(walk);
    }

    under == null ? _expanded.clear() : walk(under);
    _changed();
  }

  /// The selected nodes.
  Set<T> get selected => Set.unmodifiable(_selected);

  /// Selects these nodes in place of all others. With [selectsDescendants] also
  /// everything under them.
  set selected(Set<T> nodes) {
    _put(nodes);
    notifyListeners();
  }

  void _put(Iterable<T> nodes) {
    _selected
      ..clear()
      ..addAll(nodes);
    assert(
      multiSelectionEnabled || _selected.length < 2,
      'Set multiSelectionEnabled to select several nodes.',
    );
    _spread();
  }

  /// Whether [node] is selected.
  bool isSelected(T node) => _selected.contains(node);

  /// Whether some of what is under [node] is selected, but not all of it. Only with
  /// [selectsDescendants].
  bool isPartlySelected(T node) => _partly.contains(node);

  /// Selects [node] in place of any other. With [multiSelectionEnabled] it adds
  /// or removes the node, and with [selectsDescendants] everything under it.
  void select(T node) {
    if (!multiSelectionEnabled) {
      _selected
        ..clear()
        ..add(node);
    } else if (selectsDescendants) {
      _mark(node, selected: !isSelected(node));
      _settle();
    } else if (!_selected.remove(node)) {
      _selected.add(node);
    }
    notifyListeners();
  }

  void _mark(T node, {required bool selected}) {
    selected ? _selected.add(node) : _selected.remove(node);
    for (final child in childrenOf(node)) {
      _mark(child, selected: selected);
    }
  }

  // Selects what is under a selected node.
  void _spread() {
    if (!selectsDescendants) return;
    if (_selected.isEmpty) return _partly.clear();
    void walk(T node) {
      final children = childrenOf(node);
      if (isSelected(node)) _selected.addAll(children);
      children.forEach(walk);
    }

    _roots.forEach(walk);
    _settle();
  }

  // Selects each node whose children are all selected, and no other one that has
  // any.
  void _settle() {
    _partly.clear();
    void walk(T node) {
      final children = childrenOf(node);
      if (children.isEmpty) return;
      children.forEach(walk);
      if (children.every(isSelected)) {
        _selected.add(node);
      } else {
        _selected.remove(node);
        if (children.any((c) => isSelected(c) || isPartlySelected(c))) {
          _partly.add(node);
        }
      }
    }

    _roots.forEach(walk);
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

/// A node that the user puts in another place of a [RawTree].
///
/// Take the node out of the children of [fromParent] at [fromIndex], put it into
/// those of [parent] at [index], and call [RawTreeController.refresh].
///
/// {@category Data display}
@immutable
class RawTreeMove<T extends Object> {
  /// A move of [node].
  const RawTreeMove({
    required this.node,
    required this.fromParent,
    required this.fromIndex,
    required this.parent,
    required this.index,
  });

  /// The node that is moved, with everything under it.
  final T node;

  /// The parent it has; null at the top.
  final T? fromParent;

  /// Its place among the children of [fromParent], from 0.
  final int fromIndex;

  /// The parent it gets; null at the top.
  final T? parent;

  /// Its place among the children of [parent], from 0, counted without the node
  /// itself.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is RawTreeMove<T> &&
      other.node == node &&
      other.fromParent == fromParent &&
      other.fromIndex == fromIndex &&
      other.parent == parent &&
      other.index == index;

  @override
  int get hashCode => Object.hash(node, fromParent, fromIndex, parent, index);

  @override
  String toString() =>
      'RawTreeMove($node, $fromParent $fromIndex → $parent $index)';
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
    this.partlySelected = false,
    this.loading = false,
    this.select = _nothing,
    this.isTarget = false,
  });

  static void _nothing() {}

  /// The node and its place in the tree.
  final RawTreeRow<T> row;

  /// Whether it has children, for an arrow that opens it.
  final bool hasChildren;

  /// Whether it is open.
  final bool expanded;

  /// Whether it is selected.
  final bool selected;

  /// Whether only some of what is under it is selected, for a check box that shows
  /// a line ([RawTreeController.selectsDescendants]).
  final bool partlySelected;

  /// Whether its children are on their way ([RawTreeController.loadChildren]).
  final bool loading;

  /// The row's states; [WidgetState.focused] while the keyboard is on it, and
  /// [WidgetState.dragged] in its place while the node is moved.
  final Set<WidgetState> states;

  /// Opens or closes it, for a press on the arrow.
  final VoidCallback toggle;

  /// Selects it as [RawTreeController.select] does, for a press on its check box.
  final VoidCallback select;

  /// Whether the node that is moved goes into this one. Show it as on a folder
  /// that something is held over.
  final bool isTarget;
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
    this.onPressed,
    this.onActivate,
    this.onMove,
    this.canMove,
    this.lineBuilder,
    this.feedbackBuilder,
    this.levelHint,
    this.semanticLabel,
    this.mouseCursor,
  }) : assert(
         onMove == null || lineBuilder != null,
         'Show where a node goes between two rows: set lineBuilder.',
       );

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

  /// What a press on a row and Enter do, where that is something else than to select
  /// the node and to open or close it. [onActivate] isn't called then.
  ///
  /// Space does the same, but selects the node with
  /// [RawTreeController.multiSelectionEnabled]. In a tree with check boxes a row may
  /// open on a press, and only its box select it:
  ///
  /// ```dart
  /// RawTree<String>(
  ///   controller: controller,
  ///   labelOf: (node) => node,
  ///   onPressed: (item) => item.hasChildren ? item.toggle() : item.select(),
  ///   rowBuilder: (context, item) => Row(
  ///     children: [
  ///       GestureDetector(
  ///         onTap: item.select,
  ///         child: Text(item.selected ? '☑' : '☐'),
  ///       ),
  ///       Text(item.row.node),
  ///     ],
  ///   ),
  /// )
  /// ```
  final ValueChanged<RawTreeItem<T>>? onPressed;

  /// Called when a node without children is pressed, such as to open a file,
  /// and for Enter on any node. Null makes Enter open and close.
  final ValueChanged<T>? onActivate;

  /// Called when a node is put in another place; null disables moving. A mouse
  /// drags it, and a finger that holds it first. Alt+Enter, on a Mac Option+Return,
  /// takes it with the keyboard; the arrow keys move it, Enter puts it down and
  /// Escape puts it back. A closed node opens as something rests on it.
  ///
  /// The selected nodes go together ([RawTreeController.multiSelectionEnabled]).
  /// It is called once for each, in order and before anything is drawn, so an app
  /// can undo them as one step. Each place is counted after the move before it.
  ///
  /// ```dart
  /// RawTree<String>(
  ///   controller: controller,
  ///   labelOf: (node) => node,
  ///   rowBuilder: (context, item) => Text(item.row.node),
  ///   lineBuilder: (context, depth) => const SizedBox(height: 2),
  ///   onMove: (move) {},
  /// )
  /// ```
  final ValueChanged<RawTreeMove<T>>? onMove;

  /// Returns whether a node can go to a place, such as into a folder but not into
  /// a file; null allows every place. A node never goes into itself.
  final bool Function(RawTreeMove<T> move)? canMove;

  /// Builds the line between two rows where a node would go. Begin it where a row
  /// of that `depth` begins. Needed with [onMove].
  final Widget Function(BuildContext context, int depth)? lineBuilder;

  /// Builds what goes along as a node is moved, at most as large as its row: give it
  /// a background, as it lies over other rows. Without it, or where it returns null,
  /// the row itself goes along.
  ///
  /// Away from its row it stands beside a mouse and above a finger, so that the
  /// folder there can be read. The row itself is no wider than 240 then.
  final Widget? Function(BuildContext context, RawDrag<T> drag)?
  feedbackBuilder;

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
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTreeMove<T>>>.has('onMove', onMove),
      )
      ..add(
        ObjectFlagProperty<bool Function(RawTreeMove<T> move)>.has(
          'canMove',
          canMove,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, int depth)
        >.has('lineBuilder', lineBuilder),
      )
      ..add(ObjectFlagProperty.has('feedbackBuilder', feedbackBuilder))
      ..add(
        ObjectFlagProperty<
          String Function(int level, int position, int count)
        >.has('levelHint', levelHint),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// Where the nodes that are moved would go.
@immutable
class _Place<T extends Object> {
  const _Place(this.parent, {this.before, this.isInto = false});

  // The node they go under; null at the top.
  final T? parent;

  // The child of it they go before; null behind the last.
  final T? before;

  // Over the parent itself, so that no line shows the place.
  final bool isInto;

  @override
  bool operator ==(Object other) =>
      other is _Place<T> &&
      other.parent == parent &&
      other.before == before &&
      other.isInto == isInto;

  @override
  int get hashCode => Object.hash(parent, before, isInto);
}

// How a row shows the place.
enum _Shows { lineAbove, lineBelow, target }

// The nodes that are moved.
class _HeldNodes<T extends Object> extends DraggedThing implements NearSpot {
  _HeldNodes(
    this.tree,
    this.page,
    this.node,
    this.items, {
    required this.themes,
    required this.feedback,
    required this.face,
    required super.byKeys,
  });

  final _RawTreeState<T> tree;
  final DragPage page;

  @override
  Object get taken => node;

  // The one that was taken; [items] go along with it.
  final T node;

  // What the app builds for them, if anything, and the row itself.
  final CapturedThemes themes;
  final Widget? Function(BuildContext context) feedback;
  final WidgetBuilder face;

  @override
  final List<T> items;

  // The parent it was put under.
  T? put;

  @override
  RawMotion get motion => dragGoesBack;

  // The places for it are in the tree, so only over its own row.
  @override
  bool get isInside => rectInView(home)?.contains(pointer) ?? false;

  @override
  RenderBox? get home => tree._rows[node]?.box;

  @override
  Widget build(BuildContext context, Animation<double> lift) => themes.wrap(
    Builder(
      builder: (context) => carried(feedback(context), () => face(context)),
    ),
  );

  @override
  DragSpot? spotNear(Offset at) => tree._isBelow(at) ? tree : null;

  @override
  void changed() {
    for (final item in {node, ...items}) {
      tree._rows[item]?.changed();
    }
  }

  @override
  void putBack() => page.end(this);

  @override
  void released() => page.end(this);

  @override
  bool settle({required bool putBack}) {
    if (!tree.mounted) return false;
    final words = RawWidgetsLocalizations.of(tree.context);
    page.dragging.say(switch (page.placedAt) {
      final place? when !putBack => [
        words.boardPutDownLabel,
        place,
      ].join(words.listSeparator),
      _ => words.boardPutBackLabel,
    });
    final home = this.home;
    // It went into a closed node, and the focus with it.
    if (home == null && byKeys) tree._focusFolder(put);
    return home != null;
  }

  @override
  void reveal() {
    if (byKeys) home?.showOnScreen();
  }
}

class _RawTreeState<T extends Object> extends State<RawTree<T>>
    with TickerProviderStateMixin
    implements DragSpot {
  final Map<T, FocusNode> _nodes = {};
  final Map<T, _TreeRowState<T>> _rows = {};
  final RawTypedLetters _letters = RawTypedLetters();
  T? _current;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _findPage();
  }

  @override
  void didUpdateWidget(RawTree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
      _letGoOfLost();
    }
    if ((oldWidget.onMove == null) != (widget.onMove == null)) _findPage();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _rest?.cancel();
    _closes?.cancel();
    _page
      ?..removeListener(_carried)
      ..removeSpot(this);
    _own?.dispose();
    _letters.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {});
    _letGoOfLost();
  }

  FocusNode _node(T node) => _nodes.putIfAbsent(
    node,
    () =>
        FocusNode(debugLabel: 'RawTree row')
          ..addListener(() => _focusChanged(node)),
  );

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
    if (widget.onPressed case final pressed?) {
      return pressed(_itemOf(row, const {}));
    }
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
    if (_heldByKeys case final held? when held.node == row.node) {
      return _page!.key(held, event);
    }
    if (takesWithAltEnter(event) && widget.onMove != null && !isTextFocused) {
      _pickUp(row.node);
      return KeyEventResult.handled;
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
      } else if (c.childrenOf(node).firstOrNull case final first?
          // A Mac's outline stays where it is.
          when defaultTargetPlatform != TargetPlatform.macOS) {
        _focus(first);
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
      if (widget.onPressed != null) {
        _press(row);
      } else if (widget.onActivate != null) {
        widget.onActivate!(node);
      } else {
        c.toggle(node);
      }
    } else if (key == LogicalKeyboardKey.space) {
      if (event is! KeyDownEvent) return KeyEventResult.handled;
      if (widget.onPressed != null && !c.multiSelectionEnabled) {
        _press(row);
      } else {
        c.select(node);
      }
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

  // -- Moving nodes ------------------------------------------------------

  // What carries the nodes: the page round the tree, else its own.
  DragPage? _page, _own;

  // Where the held nodes would go, and the row that shows it.
  _Place<T>? _place;
  (T, _Shows, int)? _shown;
  // What the pointer was over as the place was looked for last: the row, and the
  // quarter of it.
  (List<RawTreeRow<T>>, int, int)? _over;
  // Opens the node that something rests on.
  Timer? _rest;

  // The rows as they were built last.
  List<RawTreeRow<T>> _built = const [];

  // The nodes that were open as something was taken, and what closes the others
  // again once it has gone on.
  Set<T>? _wasOpen;
  Timer? _closes;
  Set<T> _left = {};

  void _findPage() {
    final page =
        DragPageScope.maybeOf(context) ??
        (widget.onMove == null ? null : _own ??= DragPage(this, vsync: this));
    _own?.dragging.letGoIfHidden();
    if (identical(page, _page)) return;
    _page
      ?..removeListener(_carried)
      ..removeSpot(this);
    _page = page
      ?..addListener(_carried)
      ..spots.add(this);
  }

  _HeldNodes<T>? get _held => switch (_page?.dragging.held) {
    final _HeldNodes<T> held when identical(held.tree, this) => held,
    _ => null,
  };

  _HeldNodes<T>? get _heldByKeys => switch (_held) {
    final held? when held.byKeys && !held.landing => held,
    _ => null,
  };

  // The rows by their nodes.
  List<RawTreeRow<T>>? _mapped;
  Map<T, RawTreeRow<T>> _byNode = {};
  RawTreeRow<T>? _rowOf(T? node) {
    final rows = widget.controller.rows;
    if (!identical(rows, _mapped)) {
      _mapped = rows;
      _byNode = {for (final row in rows) row.node: row};
    }
    return _byNode[node];
  }

  List<T> _childrenOf(T? parent) => parent == null
      ? widget.controller._roots
      : widget.controller.childrenOf(parent);

  bool _isOpen(T node) =>
      widget.controller.isExpanded(node) &&
      widget.controller.childrenOf(node).isNotEmpty;

  // Whether [node] is [round] or lies under it.
  bool _isWithin(T? node, T round) {
    for (var at = node; at != null; at = _rowOf(at)?.parent) {
      if (at == round) return true;
    }
    return false;
  }

  // The children of [parent] that stay where they are, from the one at [from].
  T? _firstChild(_HeldNodes<T> held, T? parent, {int from = 0}) =>
      _childrenOf(parent)
          .skip(from)
          .where((child) => !held.items.contains(child))
          .firstOrNull;

  // The nodes that go with [node]: what is selected, without what lies under
  // another of them.
  List<T> _takenWith(T node) {
    final c = widget.controller;
    final together = {
      if (c.multiSelectionEnabled && c.isSelected(node))
        ...c._selected
      else
        ..._page!.takenWith<T>(node),
    };
    final taken = <T>[];
    int? under;
    for (final row in c.rows) {
      if (under != null && row.depth > under) continue;
      under = null;
      if (!together.contains(row.node)) continue;
      under = row.depth;
      taken.add(row.node);
    }
    return List.unmodifiable(taken);
  }

  _HeldNodes<T> _take(T node, {required bool byKeys}) {
    final page = _page!, build = widget.rowBuilder;
    final item = _itemOf(_rowOf(node)!, const {}), items = _takenWith(node);
    final drag = RawDrag(taken: node, items: items);
    final feedback = widget.feedbackBuilder;
    return _HeldNodes(
      this,
      page,
      node,
      items,
      byKeys: byKeys,
      themes: InheritedTheme.capture(from: context, to: page.state.context),
      feedback: (context) => feedback?.call(context, drag),
      face: (context) => build(context, item),
    );
  }

  RawTreeItem<T> _itemOf(RawTreeRow<T> row, Set<WidgetState> states) {
    final c = widget.controller, node = row.node;
    return RawTreeItem(
      row: row,
      hasChildren: c.hasChildren(node),
      expanded: c.isExpanded(node),
      selected: c.isSelected(node),
      partlySelected: c.isPartlySelected(node),
      loading: c.isLoading(node),
      states: states,
      toggle: () => _toggle(node),
      select: () => c.select(node),
      isTarget: switch (_shown) {
        (final target, _Shows.target, _) => target == node,
        _ => false,
      },
    );
  }

  void _pointerDown(T node, PointerDownEvent event) {
    final page = _page;
    if (page == null ||
        widget.onMove == null ||
        event.buttons != kPrimaryButton ||
        page.dragging.held != null) {
      return;
    }
    page.dragging.pointerDown(
      event,
      context: _rows[node]?.context,
      key: node,
      rest: kLongPressTimeout,
      take: (position) {
        final box = _rows[node]?.box;
        if (!mounted || box == null || _rowOf(node) == null) return null;
        if (page.dragging.held != null) return null;
        return page.takeAt(
          _take(node, byKeys: false)..size = box.size,
          corner: box.localToGlobal(Offset.zero),
          pointer: position,
        );
      },
    );
  }

  void _pickUp(T node) {
    final page = _page, row = _rowOf(node);
    if (page == null || row == null || page.dragging.held != null) return;
    _node(node).requestFocus();
    final held = _take(node, byKeys: true);
    // It starts where it is.
    _place = _placeAfter(held, row);
    _mark();
    page.take(held, label: widget.labelOf(node), at: this);
  }

  // The focus left a node that the keyboard holds: it is put down.
  void _focusChanged(T node) {
    bool isLeft() =>
        _heldByKeys?.node == node && !(_nodes[node]?.hasFocus ?? true);
    if (!isLeft()) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && isLeft()) _page!.dragging.put(_held!, commit: true);
      })
      ..ensureVisualUpdate();
  }

  void _focusFolder(T? folder) {
    for (var at = folder; at != null; at = null) {
      if (_rowOf(at) != null) _focus(at);
    }
  }

  // The app took away what is held: nothing is held any more.
  void _letGoOfLost() {
    final held = _held;
    if (held == null || held.landing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(held, _held) || held.landing) return;
      if (held.items.every((node) => _rowOf(node) != null)) return;
      _page!.dragging.letGo();
      held.changed();
    });
  }

  // The moves that bring [nodes] to [to], each counted after those before it.
  // One that is there already isn't moved.
  List<RawTreeMove<T>> _movesTo(List<T> nodes, _Place<T> to) {
    final lists = <T?, List<T>>{};
    List<T> of(T? parent) => lists[parent] ??= [..._childrenOf(parent)];
    final moves = <RawTreeMove<T>>[];
    for (final node in nodes) {
      final parent = _rowOf(node)?.parent;
      final from = of(parent), into = of(to.parent);
      final at = from.indexOf(node);
      if (at < 0) continue;
      from.removeAt(at);
      final before = to.before;
      final index = before == null ? into.length : into.indexOf(before);
      if (index < 0) return const [];
      into.insert(index, node);
      if (parent == to.parent && at == index) continue;
      moves.add(
        RawTreeMove(
          node: node,
          fromParent: parent,
          fromIndex: at,
          parent: to.parent,
          index: index,
        ),
      );
    }
    return moves;
  }

  _Place<T>? _firstAllowed(_HeldNodes<T> held, Iterable<_Place<T>> places) {
    final can = widget.canMove;
    for (final place in places) {
      if (can == null || _movesTo(held.items, place).every(can)) return place;
    }
    return null;
  }

  // Behind [row], beside it.
  _Place<T> _placeAfter(_HeldNodes<T> held, RawTreeRow<T> row) => _Place(
    row.parent,
    before: _firstChild(held, row.parent, from: row.position + 1),
  );

  // The row at [at] on the screen, as built last, and how far down in it from 0
  // to 1: below 0 above the first row, above 1 below the last.
  (int, double)? _rowAt(Offset at) {
    final tree = context.findRenderObject();
    if (tree is! RenderBox || !tree.hasSize) return null;
    final y = tree.globalToLocal(at).dy;
    var low = 0, high = _built.length - 1;
    while (low <= high) {
      final middle = (low + high) ~/ 2;
      final box = _rows[_built[middle].node]?.box;
      if (box == null) return null;
      final top = box.localToGlobal(Offset.zero, ancestor: tree).dy;
      if (y < top) {
        high = middle - 1;
      } else if (y >= top + box.size.height) {
        low = middle + 1;
      } else {
        return (middle, (y - top) / math.max(1, box.size.height));
      }
    }
    if (_built.isEmpty) return null;
    return low >= _built.length ? (_built.length - 1, 2) : (low, -1);
  }

  // Below the last row, in what scrolls the tree. What is beside that, as in a page
  // that scrolls as a whole, isn't meant.
  bool _isBelow(Offset at) {
    if (!mounted) return false;
    final tree = context.findRenderObject(),
        list = context
            .findAncestorStateOfType<ScrollableState>()
            ?.context
            .findRenderObject();
    if (tree is! RenderBox || list is! RenderBox) return false;
    final Offset(:dx, :dy) = tree.globalToLocal(at);
    return dx >= 0 &&
        dx < tree.size.width &&
        dy >= tree.size.height &&
        list.size.contains(list.globalToLocal(at));
  }

  // The places that a pointer on [row] may mean, the likeliest first. In the upper
  // quarter of a row that is before it, in the lower one behind it, and between
  // them in it. Where none of these is allowed, as in folders that sort what is in
  // them, it is the node that the row is in.
  List<_Place<T>> _placesOn(
    _HeldNodes<T> held,
    RawTreeRow<T> row,
    int quarter,
  ) {
    final node = row.node;
    final before = _Place<T>(row.parent, before: node),
        into = _Place<T>(node, isInto: true),
        after = _isOpen(node)
            ? _Place<T>(node, before: _firstChild(held, node))
            : _placeAfter(held, row);
    return [
      ...switch (quarter) {
        0 => [before, into, after],
        1 => [into, before, after],
        2 => [into, after, before],
        _ => [after, into, before],
      },
      if (row.parent case final parent?) _Place(parent, isInto: true),
    ];
  }

  @override
  bool takes(DraggedThing thing) =>
      widget.onMove != null &&
      thing is _HeldNodes<T> &&
      identical(thing.tree, this);

  @override
  void aim(DraggedThing thing, double seconds) {
    final held = thing as _HeldNodes<T>;
    final found = _rowAt(held.pointer);
    if (found == null) return _goTo(held, null);
    final (index, down) = found;
    final quarter = down > 1 ? 4 : (down * 4).floor().clamp(0, 3);
    final over = (_built, index, quarter);
    if (over == _over) return;
    _over = over;
    final row = _built[index];
    _goTo(
      held,
      quarter == 4
          ? _firstAllowed(held, [_Place<T>(null)])
          : held.items.any((item) => _isWithin(row.node, item))
          ? null
          : _firstAllowed(held, _placesOn(held, row, quarter)),
    );
  }

  void _goTo(_HeldNodes<T> held, _Place<T>? to) {
    if (to == _place) return;
    _place = to;
    _mark();
    _rest?.cancel();
    if (held.byKeys) return;
    RawHaptics.of(context).selectionChanged?.call();
    final folder = to != null && to.isInto ? to.parent : null;
    if (folder == null || _isOpen(folder)) return;
    _rest = Timer(dragOpensAfter, () {
      if (!mounted || _place != to) return;
      widget.controller.expand(folder);
      _page?.dragging.follow();
    });
  }

  // Shows the place, and no longer the one before.
  void _mark() {
    final before = _shown, now = _shown = _showing();
    if (before == now) return;
    for (final node in {before?.$1, now?.$1}) {
      _rows[node]?.changed();
    }
  }

  // The row that shows the place, how, and how deep a line begins.
  (T, _Shows, int)? _showing() {
    final place = _place;
    if (place == null) return null;
    final rows = widget.controller.rows, parent = _rowOf(place.parent);
    if (place.parent != null && parent == null) return null;
    if (place.isInto) return (parent!.node, _Shows.target, 0);
    if (place.before case final before?) {
      final row = _rowOf(before);
      return row == null ? null : (before, _Shows.lineAbove, row.depth);
    }
    // Behind everything that is in the parent.
    final depth = parent == null ? 0 : parent.depth + 1;
    var next = parent == null ? rows.length : rows.indexOf(parent) + 1;
    while (next < rows.length && rows[next].depth >= depth) {
      next++;
    }
    if (next < rows.length) return (rows[next].node, _Shows.lineAbove, depth);
    return rows.isEmpty ? null : (rows.last.node, _Shows.lineBelow, depth);
  }

  @override
  void leave(DraggedThing thing) {
    _rest?.cancel();
    _place = null;
    _over = null;
    if (mounted) _mark();
  }

  @override
  bool put(DraggedThing thing) {
    final held = thing as _HeldNodes<T>, place = _place, move = widget.onMove;
    if (place == null || move == null) return false;
    held.put = place.parent;
    _movesTo(held.items, place).forEach(move);
    return true;
  }

  // All places there are, from top to bottom.
  List<_Place<T>> _places(_HeldNodes<T> held) {
    final places = <_Place<T>>[];
    void walk(T? parent) {
      for (final node in _childrenOf(parent)) {
        if (held.items.contains(node)) continue;
        places.add(_Place(parent, before: node));
        _isOpen(node) ? walk(node) : places.add(_Place(node, isInto: true));
      }
      places.add(_Place(parent));
    }

    walk(null);
    return places;
  }

  // The place to come to from outside with [step].
  _Place<T>? _entry(_HeldNodes<T> held, DragStep step) {
    final places = _places(held);
    final fromEnd = step == DragStep.up || step == DragStep.last;
    return _firstAllowed(held, fromEnd ? places.reversed : places);
  }

  // The next allowed place above or below [place].
  _Place<T>? _beside(
    _HeldNodes<T> held,
    _Place<T> place, {
    required bool isBelow,
  }) {
    final places = _places(held);
    return _firstAllowed(
      held,
      (isBelow ? places : places.reversed)
          .skipWhile((other) => other != place)
          .skip(1),
    );
  }

  @override
  void enter(DraggedThing thing, DragStep step) {
    final held = thing as _HeldNodes<T>;
    _goTo(held, _entry(held, step));
  }

  @override
  bool step(DraggedThing thing, DragStep step) {
    final held = thing as _HeldNodes<T>, place = _place;
    if (place == null) return false;
    final to = switch (step) {
      DragStep.down || DragStep.next => _beside(held, place, isBelow: true),
      DragStep.up || DragStep.last => _beside(held, place, isBelow: false),
      _
          when (step == DragStep.right) ==
              (Directionality.of(context) == TextDirection.ltr) =>
        _into(held, place),
      _ => _outOf(held, place),
    };
    if (to == null) return false;
    _goTo(held, to);
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) {
    final held = thing as _HeldNodes<T>, place = _place;
    final to = enters
        ? _entry(held, step)
        : place == null
        ? null
        : _beside(held, place, isBelow: step == DragStep.next);
    return to == null ? null : _labelOf(to, held);
  }

  // Opens a closed node and goes into it.
  _Place<T>? _into(_HeldNodes<T> held, _Place<T> place) {
    final folder = place.parent;
    if (!place.isInto || folder == null) return null;
    if (_isOpen(folder) || !widget.controller.hasChildren(folder)) return null;
    final to = _firstAllowed(held, [
      _Place(folder, before: _firstChild(held, folder)),
    ]);
    widget.controller.expand(folder);
    return to ?? place;
  }

  // Out of the node that the place is in, behind that.
  _Place<T>? _outOf(_HeldNodes<T> held, _Place<T> place) {
    final folder = place.isInto ? _rowOf(place.parent)?.parent : place.parent;
    final row = _rowOf(folder);
    return row == null ? null : _firstAllowed(held, [_placeAfter(held, row)]);
  }

  @override
  String get placeLabel => switch (_place) {
    final place? => _labelOf(place, _held),
    null => '',
  };

  String _labelOf(_Place<T> place, _HeldNodes<T>? held) {
    final parent = place.parent;
    if (place.isInto && parent != null) return widget.labelOf(parent);
    final words = RawWidgetsLocalizations.of(context);
    final moved = held?.items ?? const [];
    final others = [
      for (final child in _childrenOf(parent))
        if (!moved.contains(child)) child,
    ];
    final before = place.before;
    final at = before == null ? others.length : others.indexOf(before);
    return [
      ?parent == null ? widget.semanticLabel : widget.labelOf(parent),
      words.positionLabel(at + 1, others.length + moved.length),
    ].join(words.listSeparator);
  }

  @override
  Rect? get placeRect => rectInView(_rows[_shown?.$1]?.box);

  @override
  void reveal() => bringIntoView(_rows[_shown?.$1]?.box);

  @override
  bool? get hasScrolled => null;

  // Something in the page was taken, goes on or was let go of: a node that opened
  // for it closes again.
  void _carried() {
    final held = _page?.dragging.held;
    if (held != null && !held.byKeys && !held.landing) {
      if (_wasOpen != null) return;
      _wasOpen = {...widget.controller._expanded};
      _closes = Timer.periodic(dragOpensAfter, (_) => _closeLeft());
      return;
    }
    if (_wasOpen == null) return;
    final over = _page?.placedAt == null ? null : _nodeUnder(held);
    _closes?.cancel();
    _closeAll([
      for (final node in _opened)
        if (!_isWithin(over, node)) node,
    ]);
    _wasOpen = null;
    _left = {};
  }

  Set<T> get _opened =>
      widget.controller._expanded.difference(_wasOpen ?? const {});

  T? _nodeUnder(DraggedThing? held) {
    final tree = context.findRenderObject();
    if (held == null || tree is! RenderBox || !tree.hasSize) return null;
    if (!tree.size.contains(tree.globalToLocal(held.pointer))) return null;
    final row = _rowAt(held.pointer);
    return row == null ? null : _built[row.$1].node;
  }

  // Closes what was opened and then left, a while after that.
  void _closeLeft() {
    if (!mounted || _opened.isEmpty) return;
    final over = _nodeUnder(_page?.dragging.held);
    final left = {
      for (final node in _opened)
        if (!_isWithin(over, node)) node,
    };
    _closeAll(left.intersection(_left));
    _left = left;
  }

  void _closeAll(Iterable<T> nodes) {
    if (nodes.isEmpty || !mounted) return;
    nodes.toList().forEach(widget.controller.collapse);
    _page?.dragging.follow();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final rows = _built = c.rows;
    final shown = {for (final r in rows) r.node};
    // The app may have taken away where it would go.
    if (_place case final place?
        when place.parent != null && !shown.contains(place.parent) ||
            place.before != null && !shown.contains(place.before)) {
      _place = null;
    }
    _shown = _showing();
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
    for (final row in rows) {
      _node(row.node).skipTraversal = row.node != stop;
    }
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed)
          _TreeRow<T>(
            key: ValueKey<Object>(row.node),
            tree: this,
            row: row,
            index: i,
          ),
      ],
    );
    final own = identical(_page, _own) ? _own : null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: widget.onMove == null
            ? column
            : MetaData(
                metaData: this,
                behavior: HitTestBehavior.translucent,
                child: own == null
                    ? column
                    : DragPageLayer(page: own, child: column),
              ),
      ),
    );
  }
}

// A row of the tree. As nodes are moved only the rows that change are built again.
class _TreeRow<T extends Object> extends StatefulWidget {
  const _TreeRow({
    super.key,
    required this.tree,
    required this.row,
    required this.index,
  });

  final _RawTreeState<T> tree;
  final RawTreeRow<T> row;
  final int index;

  @override
  State<_TreeRow<T>> createState() => _TreeRowState<T>();
}

class _TreeRowState<T extends Object> extends State<_TreeRow<T>> {
  @override
  void initState() {
    super.initState();
    widget.tree._rows[widget.row.node] = this;
  }

  @override
  void dispose() {
    final rows = widget.tree._rows, node = widget.row.node;
    if (identical(rows[node], this)) rows.remove(node);
    super.dispose();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  RenderBox? get box => switch (mounted ? context.findRenderObject() : null) {
    final RenderBox box when box.attached && box.hasSize => box,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final tree = widget.tree, row = widget.row, node = row.node;
    final c = tree.widget.controller, moves = tree.widget.onMove != null;
    final words = RawWidgetsLocalizations.of(context);
    final held = tree._held;
    final isHeld =
        held != null && (held.node == node || held.items.contains(node));
    final byKeys = switch (tree._heldByKeys) {
      final held? when held.node == node => held,
      _ => null,
    };
    // What a press doesn't do any more, a screen reader has an action for.
    final presses = tree.widget.onPressed != null;
    final actions = {
      if (presses && c.multiSelectionEnabled)
        CustomSemanticsAction(
          label: words.selectForLabel(tree.widget.labelOf(node)),
        ): () =>
            c.select(node),
      if (moves && byKeys == null)
        CustomSemanticsAction(label: words.boardPickUpLabel): () =>
            tree._pickUp(node),
    };
    final isSelected = c.isSelected(node), checks = c.selectsDescendants;
    final expanded = c.hasChildren(node) ? c.isExpanded(node) : null;
    void toggle() => tree._toggle(node);
    Widget face(BuildContext context, Set<WidgetState> states) =>
        tree.widget.rowBuilder(
          context,
          tree._itemOf(row, {...states, if (isHeld) WidgetState.dragged}),
        );
    final button = RawButton(
      focusNode: tree._node(node),
      onPressed: byKeys == null
          ? () => tree._press(row)
          : () => tree._page!.dragging.put(byKeys, commit: true),
      mouseCursor: tree.widget.mouseCursor,
      onKeyEvent: (_, event) => tree._key(row, widget.index, event),
      selected: isSelected,
      semanticSelected: checks ? null : isSelected,
      checked: checks ? isSelected : null,
      mixed: c.isPartlySelected(node),
      expanded: presses ? null : expanded,
      semanticLabel: tree.widget.labelOf(node),
      semanticValue: c.isLoading(node) ? words.loadingLabel : null,
      semanticHint: [
        (tree.widget.levelHint ?? words.treeLevelHint)(
          row.depth + 1,
          row.position + 1,
          row.siblingCount,
        ),
        if (moves) words.boardItemHint(altEnterLabel(context)),
      ].join(words.listSeparator),
      excludeSemantics: !moves && !presses,
      // In the button, so that the actions are its own.
      builder: (context, states, _) {
        Widget child = face(context, states);
        if (!moves && !presses) return child;
        child = HeldSemantics(
          page: byKeys == null ? null : tree._page,
          actions: actions,
          child: ExcludeSemantics(child: child),
        );
        if (!presses || expanded == null) return child;
        return Semantics(
          expanded: expanded,
          onExpand: expanded ? null : toggle,
          onCollapse: expanded ? toggle : null,
          child: child,
        );
      },
    );
    if (!moves && !presses) return button;
    if (!moves) return RawWebSemanticsActions(actions: actions, child: button);
    return RawWebSemanticsActions(
      actions: actions,
      child: Listener(
        onPointerDown: (event) => tree._pointerDown(node, event),
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            button,
            if (tree._shown case (final at, final how, final depth)
                when at == node && how != _Shows.target)
              Positioned(
                left: 0,
                right: 0,
                top: how == _Shows.lineAbove ? 0 : null,
                bottom: how == _Shows.lineBelow ? 0 : null,
                // Half on each of the two rows.
                child: FractionalTranslation(
                  translation: Offset(0, how == _Shows.lineAbove ? -.5 : .5),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: tree.widget.lineBuilder!(context, depth),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
