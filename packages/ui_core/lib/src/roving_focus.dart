/// A group of controls that Tab reaches once, with the arrow keys moving
/// inside.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/scroll_least.dart';
import 'internal/toolbar_scope.dart';
import 'roving_focus_intent.dart';
import 'tabs.dart' show RawTabGroup;

/// Makes Tab reach a group of controls only once, and the arrow keys move
/// between them, as in a toolbar.
///
/// Put each control in a [RawRovingFocusItem]. Tab goes to the selected item,
/// or else to the first. The arrow keys move only the focus, and scroll to the item
/// that has it; to select at the same time, use [RawRovingFocusItem.onMovedTo].
///
/// A [RawTabGroup] and a `RawSegmentedButton` already work like this. To change
/// what a key does, handle [RawRovingFocusIntent].
///
/// ```dart
/// RawRovingFocusGroup(
///   orientation: Axis.horizontal,
///   child: Row(
///     children: [
///       RawRovingFocusItem(
///         focusNode: focusNode,
///         selected: true,
///         onMovedTo: () {},
///         child: RawButton(
///           focusNode: focusNode,
///           onPressed: () {},
///           builder: (context, states, _) => const Text('Bold'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawRovingFocusGroup extends StatefulWidget {
  /// A group of the [RawRovingFocusItem]s in [child].
  const RawRovingFocusGroup({
    super.key,
    required this.child,
    this.orientation,
    this.loop = true,
    this.homeAndEnd = true,
    this.textDirection,
    this.shortcuts,
  });

  /// The content, with a [RawRovingFocusItem] round each control.
  final Widget child;

  /// Which arrow keys move: Left and Right for [Axis.horizontal], Up and Down
  /// for [Axis.vertical], all four for null.
  final Axis? orientation;

  /// Whether the focus goes from the last item to the first, and back.
  final bool loop;

  /// Whether Home and End go to the first and the last item.
  final bool homeAndEnd;

  /// The text direction for Left and Right; null uses the [Directionality].
  final TextDirection? textDirection;

  /// The shortcuts and what they do; null uses [defaultShortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The shortcuts of a group: the arrow keys of [orientation], and Home and
  /// End with [homeAndEnd]. Right to left, Left and Right change places.
  static Map<ShortcutActivator, Intent> defaultShortcuts({
    Axis? orientation,
    bool homeAndEnd = true,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    const next = RawRovingFocusIntent(RawRovingFocusMove.next);
    const previous = RawRovingFocusIntent(RawRovingFocusMove.previous);
    final rtl = textDirection == TextDirection.rtl;
    return {
      if (orientation != Axis.vertical) ...{
        const SingleActivator(LogicalKeyboardKey.arrowRight): rtl
            ? previous
            : next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): rtl
            ? next
            : previous,
      },
      if (orientation != Axis.horizontal) ...{
        const SingleActivator(LogicalKeyboardKey.arrowDown): next,
        const SingleActivator(LogicalKeyboardKey.arrowUp): previous,
      },
      if (homeAndEnd) ...{
        const SingleActivator(LogicalKeyboardKey.home):
            const RawRovingFocusIntent(RawRovingFocusMove.first),
        const SingleActivator(LogicalKeyboardKey.end):
            const RawRovingFocusIntent(RawRovingFocusMove.last),
      },
    };
  }

  @override
  State<RawRovingFocusGroup> createState() => _RawRovingFocusGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('orientation', orientation, defaultValue: null))
      ..add(
        FlagProperty(
          'loop',
          value: loop,
          ifFalse: 'no loop',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'homeAndEnd',
          value: homeAndEnd,
          ifFalse: 'no Home and End',
          defaultValue: true,
        ),
      )
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      );
  }
}

class _RawRovingFocusGroupState extends State<RawRovingFocusGroup> {
  final List<_RawRovingFocusItemState> _items = [];
  late final _RovingPolicy _policy = _RovingPolicy(this);
  // The group's move, which an [Actions] round the group may override.
  late final Action<RawRovingFocusIntent> _move =
      Action<RawRovingFocusIntent>.overridable(
        defaultAction: _MoveAction(this),
        context: context,
      );

  void _add(_RawRovingFocusItemState item) => _items.add(item);

  void _remove(_RawRovingFocusItemState item) => _items.remove(item);

  // The items laid out, enabled ones only when [enabledOnly], in the group's
  // order.
  List<_RawRovingFocusItemState> _ordered({bool enabledOnly = true}) {
    final items = [
      for (final item in _items)
        if (item._node.context != null && (!enabledOnly || item._enabled)) item,
    ];
    if (items.every((item) => item.widget.order != null)) {
      return items..sort((a, b) => a.widget.order!.compareTo(b.widget.order!));
    }
    final byNode = {for (final item in items) item._node: item};
    return [
      for (final node in ReadingOrderTraversalPolicy.sort(byNode.keys))
        byNode[node]!,
    ];
  }

  // The item Tab enters on: the first selected one, else the first.
  _RawRovingFocusItemState? _entry() {
    final items = _ordered();
    for (final item in items) {
      if (item.widget.selected) return item;
    }
    return items.isEmpty ? null : items.first;
  }

  _RawRovingFocusItemState? _focusedItem() {
    final primary = FocusManager.instance.primaryFocus;
    for (final item in _items) {
      if (item._node == primary) return item;
    }
    return null;
  }

  // Whether [move] goes on to the toolbar round the group: Home, End, and
  // an arrow past either end of the group.
  bool _passesOn(RawRovingFocusMove move) {
    if (!ToolbarScope.isIn(context)) return false;
    final from = _focusedItem();
    if (from == null) return false;
    final all = _ordered();
    final at = all.indexOf(from);
    return switch (move) {
      RawRovingFocusMove.first || RawRovingFocusMove.last => true,
      RawRovingFocusMove.next => at < 0 || at == all.length - 1,
      RawRovingFocusMove.previous => at <= 0,
    };
  }

  // Moves the focus from the focused item, the move [move]; the key is
  // taken whether or not the focus could move.
  bool _moveFocus(RawRovingFocusMove move) {
    final from = _focusedItem();
    if (from == null) return false;
    final all = _ordered(enabledOnly: false);
    final n = all.length;
    final at = all.indexOf(from);
    if (at < 0) return false;
    // The first enabled item [step] at a time from [start], round the ends
    // when the group loops; null when none.
    int? walk(int start, int step) {
      for (var k = 1; k <= n; k++) {
        var i = start + step * k;
        if (i < 0 || i >= n) {
          if (!widget.loop) return null;
          i %= n;
        }
        if (all[i]._enabled) return i;
      }
      return null;
    }

    final to = switch (move) {
      RawRovingFocusMove.next => walk(at, 1),
      RawRovingFocusMove.previous => walk(at, -1),
      RawRovingFocusMove.first => walk(-1, 1),
      RawRovingFocusMove.last => walk(n, -1),
    };
    if (to == null) return true;
    final target = all[to];
    target._node.requestFocus();
    final control = target._node.context!;
    if (!ScrollsByItself.isIn(control)) scrollLeast(control);
    target.widget.onMovedTo?.call();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts =
        widget.shortcuts ??
        RawRovingFocusGroup.defaultShortcuts(
          orientation: widget.orientation,
          homeAndEnd: widget.homeAndEnd,
          textDirection: widget.textDirection ?? Directionality.of(context),
        );
    return FocusTraversalGroup(
      policy: _policy,
      child: Shortcuts(
        shortcuts: shortcuts,
        // The keys alone: no semantics node of its own between the group's
        // owner (a radio group, a tab bar) and its items.
        includeSemantics: false,
        child: Actions(
          actions: {RawRovingFocusIntent: _move},
          child: _RovingScope(state: this, child: widget.child),
        ),
      ),
    );
  }
}

// The group's move: enabled while one of its items has the focus. A group
// inside an item (a segmented button in a row) finds this one as the action
// that overrides its own ([callingAction]), and keeps its own.
class _MoveAction extends Action<RawRovingFocusIntent> {
  _MoveAction(this._group);

  final _RawRovingFocusGroupState _group;

  bool get _isOwn => _group.mounted && _group._focusedItem() != null;

  @override
  bool isEnabled(RawRovingFocusIntent intent) => _isOwn
      ? !_group._passesOn(intent.move)
      : callingAction?.isEnabled(intent) ?? false;

  @override
  Object? invoke(RawRovingFocusIntent intent) =>
      _isOwn ? _group._moveFocus(intent.move) : callingAction?.invoke(intent);
}

// Reading order inside the group, its items but one left out: Tab reaches
// the focused item while the focus is in the group, else its entry.
class _RovingPolicy extends ReadingOrderTraversalPolicy {
  _RovingPolicy(this._group)
    : super(
        requestFocusCallback: FocusTraversalGroup.maybeOf(_group.context)
            ?.requestFocusCallback,
      );

  final _RawRovingFocusGroupState _group;

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final items = {for (final item in _group._items) item._node};
    final FocusNode? stop = items.contains(currentNode)
        ? currentNode
        : _group._entry()?._node;
    return super.sortDescendants(
      descendants.where((node) => node == stop || !items.contains(node)),
      currentNode,
    );
  }
}

class _RovingScope extends InheritedWidget {
  const _RovingScope({required this.state, required super.child});

  final _RawRovingFocusGroupState state;

  @override
  bool updateShouldNotify(_RovingScope oldWidget) => state != oldWidget.state;
}

/// One control of a [RawRovingFocusGroup]. Give [focusNode] to the control in
/// [child]. Outside a group it does nothing.
///
/// ```dart
/// RawRovingFocusItem(
///   focusNode: focusNode,
///   onMovedTo: () {},
///   child: RawButton(
///     focusNode: focusNode,
///     onPressed: () {},
///     builder: (context, states, _) => const Text('Bold'),
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawRovingFocusItem extends StatefulWidget {
  /// An item for the control that has [focusNode].
  const RawRovingFocusItem({
    super.key,
    required this.focusNode,
    required this.child,
    this.enabled = true,
    this.selected = false,
    this.order,
    this.onMovedTo,
  });

  /// The control's focus node, which you dispose.
  final FocusNode focusNode;

  /// The control.
  final Widget child;

  /// Whether the arrow keys go to it.
  final bool enabled;

  /// Whether it is the selected one, where Tab enters the group.
  final bool selected;

  /// Its place in the group, when that isn't the reading order. Used only when
  /// every item has one.
  final int? order;

  /// Called when a key moves the focus to it. Select it here if the selection
  /// should follow the focus.
  final VoidCallback? onMovedTo;

  @override
  State<RawRovingFocusItem> createState() => _RawRovingFocusItemState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(IntProperty('order', order, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onMovedTo', onMovedTo));
  }
}

class _RawRovingFocusItemState extends State<RawRovingFocusItem> {
  _RawRovingFocusGroupState? _group;

  FocusNode get _node => widget.focusNode;

  bool get _enabled => widget.enabled && _node.canRequestFocus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = context
        .dependOnInheritedWidgetOfExactType<_RovingScope>()
        ?.state;
    if (group != _group) {
      _group?._remove(this);
      _group = group;
      group?._add(this);
    }
  }

  @override
  void dispose() {
    _group?._remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
