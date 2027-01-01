/// A list whose items the user can put in another order.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/cancel_key.dart';
import 'internal/drags.dart' show SlopDragRecognizer;
import 'internal/reorder_drag.dart';
import 'internal/row_actions.dart';
import 'internal/row_ends.dart';
import 'localizations.dart';
import 'pressable.dart';
import 'web_semantics_actions.dart';

/// What [RawReorderableList.itemBuilder] gets: the place of the item and what
/// moves it.
///
/// {@category Layout}
@immutable
class RawReorderItemDetails {
  /// Made by the list.
  const RawReorderItemDetails({
    required this.index,
    required this.count,
    required this.handle,
    required this.moveUp,
    required this.moveDown,
    this.mouseCursor,
  });

  /// The place of the item, from 0.
  final int index;

  /// The number of items.
  final int count;

  /// Makes a widget the handle that drags the item. While it has the focus,
  /// Alt+Up and Alt+Down move the item.
  ///
  /// For a handle that changes when it is hovered or focused, use
  /// [buildHandle].
  final Widget Function(Widget handle) handle;

  /// A [handle] that [builder] draws for its states: [WidgetState.focused],
  /// [WidgetState.hovered] and [WidgetState.pressed]. [child] is passed to it,
  /// for content that doesn't change with the states.
  ///
  /// ```dart
  /// RawReorderableList<String>(
  ///   items: const ['a', 'b'],
  ///   onReorder: (from, to) {},
  ///   labelOf: (item) => item,
  ///   itemBuilder: (context, item, reorder) => Row(
  ///     children: [
  ///       Text(item),
  ///       reorder.buildHandle(
  ///         (context, states, _) =>
  ///             Text(states.contains(WidgetState.focused) ? '[=]' : '='),
  ///       ),
  ///     ],
  ///   ),
  /// )
  /// ```
  Widget buildHandle(RawButtonBuilder builder, {Widget? child}) => handle(
    _ReorderHandle(builder: builder, cursor: mouseCursor, child: child),
  );

  /// Moves the item up by one; null for the first item.
  final VoidCallback? moveUp;

  /// Moves the item down by one; null for the last item.
  final VoidCallback? moveDown;

  /// The mouse cursor over the handle ([RawReorderableList.mouseCursor]).
  final MouseCursor? mouseCursor;
}

/// A list whose [items] the user can drag to another place, or move with Alt+Up
/// and Alt+Down.
///
/// Change your list in [onReorder], or the item goes back. For rounded corners,
/// clip the whole list and not its first and last item, because an item takes
/// its corners along.
///
/// ```dart
/// RawReorderableList<String>(
///   items: const ['a', 'b'],
///   onReorder: (from, to) {},
///   labelOf: (item) => item,
///   itemBuilder: (context, item, reorder) => reorder.handle(Text(item)),
/// )
/// ```
///
/// {@category Layout}
class RawReorderableList<T extends Object> extends StatefulWidget {
  /// A list of [items] that can be moved.
  const RawReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.keyOf,
    this.proxyDecorator,
    this.longPressToDrag = true,
    this.dragWithMouse = false,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
    this.movedMessage,
    this.mouseCursor,
  });

  /// The items, in order.
  final List<T> items;

  /// Called when the user has moved an item. Remove it at `from`, then insert
  /// it at `to`.
  final void Function(int from, int to) onReorder;

  /// The mouse cursor over a handle, and over the item that is dragged; a
  /// [WidgetStateMouseCursor] can differ by state. Null uses a grabbing hand.
  final MouseCursor? mouseCursor;

  /// Builds an item, with its handle in [RawReorderItemDetails.handle].
  final Widget Function(
    BuildContext context,
    T item,
    RawReorderItemDetails reorder,
  )
  itemBuilder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// A key that is different for each item; null uses the item itself.
  final Object Function(T item)? keyOf;

  /// Builds the item while it is dragged, such as with a shadow; null leaves it
  /// as it is.
  final Widget Function(Widget child, int index, Animation<double> animation)?
  proxyDecorator;

  /// Whether a long press anywhere on an item drags it. When false, only its
  /// handle does.
  final bool longPressToDrag;

  /// Whether a mouse drags an item from anywhere on it as soon as it moves, as
  /// in an app on a Mac. When false, a mouse drags as a finger does: on the
  /// handle at once, and elsewhere only after a hold, with [longPressToDrag].
  final bool dragWithMouse;

  /// Whether the list is only as high as its items, such as in a page that
  /// scrolls.
  final bool shrinkWrap;

  /// The scroll controller, which you dispose; null creates one.
  final ScrollController? controller;

  /// The space round the items, inside the scroll view.
  final EdgeInsetsGeometry? padding;

  /// What a screen reader hears after a move; null uses
  /// [RawWidgetsLocalizations.reorderableListMovedMessage].
  final String Function(String label, int position, int count)? movedMessage;

  @override
  State<RawReorderableList<T>> createState() => _RawReorderableListState<T>();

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
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            T item,
            RawReorderItemDetails reorder,
          )
        >.has('itemBuilder', itemBuilder),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(
        ObjectFlagProperty<
          Widget Function(Widget child, int index, Animation<double> animation)
        >.has('proxyDecorator', proxyDecorator),
      )
      ..add(
        FlagProperty(
          'longPressToDrag',
          value: longPressToDrag,
          ifFalse: 'longPressToDrag: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'dragWithMouse',
          value: dragWithMouse,
          ifTrue: 'dragWithMouse',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifTrue: 'shrinkWrap',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<
          String Function(String label, int position, int count)
        >.has('movedMessage', movedMessage),
      );
  }
}

// The cursor over a handle, and over the lifted item while it is dragged:
// the given one resolved per state, or a grab cursor that is grabbing while
// an item is dragged. The same names, default and resolution as
// material_ui 1.12.0, lib/src/reorderable_list.dart (_ReorderableListViewState._itemBuilder).
MouseCursor _effectiveMouseCursor(
  MouseCursor? mouseCursor,
  Set<WidgetState> states,
) => WidgetStateProperty.resolveAs<MouseCursor>(
  mouseCursor ??
      const WidgetStateMouseCursor.fromMap(
        <WidgetStatesConstraint, MouseCursor>{
          WidgetState.dragged: SystemMouseCursors.grabbing,
          WidgetState.any: SystemMouseCursors.grab,
        },
      ),
  states,
);

// Whether an item of the list is dragged (from the frame it lifts to its
// drop), for its handles' cursors; ReorderableListView's _dragging.
class _ReorderDragging extends InheritedNotifier<ValueNotifier<bool>> {
  const _ReorderDragging({required super.notifier, required super.child});

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_ReorderDragging>()
          ?.notifier
          ?.value ??
      false;
}

// A handle [RawReorderItemDetails.handle] wraps as it is: no face states.
Widget _bareHandle(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => child!;

// A handle's face built from its states: the focus of the handle's own node
// (the one [RawReorderItemDetails.handle] puts round it) while it shows, a
// pointer over it, a pointer down on it; and the list's cursor over it.
class _ReorderHandle extends StatefulWidget {
  const _ReorderHandle({required this.builder, this.child, this.cursor});

  final RawButtonBuilder builder;
  final Widget? child;
  final MouseCursor? cursor;

  @override
  State<_ReorderHandle> createState() => _ReorderHandleState();
}

class _ReorderHandleState extends State<_ReorderHandle> {
  // Made with the handle, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _shown;
  FocusNode? _node;
  bool _focused = false;
  bool _hovered = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((shown) {
      if (mounted && shown != _focused) setState(() => _focused = shown);
    });
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final node = Focus.maybeOf(context, createDependency: false);
    if (node == _node) return;
    _node?.removeListener(_focusChanged);
    _node = node?..addListener(_focusChanged);
    _focusChanged();
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    _node?.removeListener(_focusChanged);
    _shown.dispose();
    super.dispose();
  }

  void _highlightChanged(FocusHighlightMode mode) => _focusChanged();

  // The focus Flutter would highlight, as a FocusableActionDetector reports
  // it: on the handle's node, in the traditional highlight mode.
  void _focusChanged() => _shown.onFocusChange(
    (_node?.hasFocus ?? false) &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional,
  );

  // A drag unmounts the handle it starts on (the list leaves a gap in its
  // place) while the pointer is still on it: its region's exit and the
  // pointer's up come after.
  void _press(bool down) {
    if (mounted && down != _pressed) setState(() => _pressed = down);
  }

  void _hover(bool over) {
    if (mounted && over != _hovered) setState(() => _hovered = over);
  }

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (_hovered) WidgetState.hovered,
      if (_focused) WidgetState.focused,
      if (_pressed) WidgetState.pressed,
    };
    return MouseRegion(
      cursor: _effectiveMouseCursor(widget.cursor, {
        ...states,
        if (_ReorderDragging.of(context)) WidgetState.dragged,
      }),
      onEnter: (_) => _hover(true),
      onExit: (_) => _hover(false),
      child: Listener(
        onPointerDown: (_) => _press(true),
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: widget.builder(context, states, widget.child),
      ),
    );
  }
}

// A handle's drag start, as ReorderableDragStartListener's, which tells
// [started] of the recognizer it gives the list.
class _HandleDragStart extends ReorderableDragStartListener {
  const _HandleDragStart({
    required super.index,
    required this.started,
    required this.held,
    required super.child,
  });

  final void Function(MultiDragGestureRecognizer recognizer, int pointer)
  started;
  final bool Function() held;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      final list = SliverReorderableList.maybeOf(context);
      if (list == null) return;
      final recognizer = createRecognizer()
        ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
      list.startItemDragReorder(
        index: index,
        event: event,
        recognizer: recognizer,
      );
      scrollAtEdges(recognizer, context, held: held);
      started(recognizer, event.pointer);
    },
    child: child,
  );
}

// An item's drag start: a finger's long press, and a mouse that moves.
class _ItemDragStart extends StatelessWidget {
  const _ItemDragStart({
    required this.index,
    required this.longPress,
    required this.mouse,
    required this.held,
    required this.child,
  });

  final int index;
  final bool longPress, mouse;
  final bool Function() held;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      final list = SliverReorderableList.maybeOf(context);
      if (list == null) return;
      final MultiDragGestureRecognizer recognizer;
      if (mouse && event.kind == PointerDeviceKind.mouse) {
        recognizer = SlopDragRecognizer(debugOwner: this);
      } else if (longPress) {
        recognizer = DelayedMultiDragGestureRecognizer(debugOwner: this);
      } else {
        return;
      }
      list.startItemDragReorder(
        index: index,
        event: event,
        recognizer: recognizer
          ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context),
      );
      scrollAtEdges(recognizer, context, held: held);
    },
    child: child,
  );
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);

  final int by;
}

class _RawReorderableListState<T extends Object>
    extends State<RawReorderableList<T>> {
  // Each item's focus group, by its key, so a moved item gets focus back.
  final Map<Object, FocusNode> _groups = {};

  // Whether an item is dragged: set as it lifts, cleared as it drops.
  final ValueNotifier<bool> _dragging = ValueNotifier<bool>(false);
  // The order after a move the parent has not rebuilt with yet, so a
  // second move in the same frame (a held key) starts from it.
  List<T>? _pending;

  // The offset of a list with no scroll view of its own.
  final ViewportOffset _still = ViewportOffset.zero();

  List<T> get _items => _pending ?? widget.items;

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  @override
  void didUpdateWidget(RawReorderableList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    for (final n in _groups.values) {
      n.dispose();
    }
    _dragging.dispose();
    _still.dispose();
    super.dispose();
  }

  void _move(int from, int to, {bool refocus = false}) {
    final items = _items;
    final n = items.length;
    final target = to.clamp(0, n - 1);
    if (from == target || from < 0 || from >= n) return;
    final item = items[from];
    final label = widget.labelOf(item);
    _pending = List.of(items)
      ..removeAt(from)
      ..insert(target, item);
    widget.onReorder(from, target);
    // A parent that refused the move never rebuilds: after the frame, the
    // order is the widget's again.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _pending = null)
      ..ensureVisualUpdate();
    rawAnnounce(
      context,
      (widget.movedMessage ??
          RawWidgetsLocalizations.of(context)
              .reorderableListMovedMessage)(label, target + 1, n),
    );
    if (!refocus) return;
    final group = _groups[_keyOf(item)];
    final stops = group?.traversalDescendants.toList() ?? const <FocusNode>[];
    final focused = stops.indexWhere((node) => node.hasPrimaryFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || group == null || group.context == null) return;
      final next = group.traversalDescendants.toList();
      if (next.isNotEmpty) {
        next[focused.clamp(0, next.length - 1)].requestFocus();
      }
    });
  }

  // The rows far out of sight are not there yet: a jump to that end of the list
  // brings them, in more than one frame where they differ in height.
  bool _toEnd({required bool last}) {
    if (widget.items.isEmpty) return false;
    void seek([int frames = 10]) {
      if (!mounted || widget.items.isEmpty) return;
      final items = widget.items;
      final row = _groups[_keyOf(last ? items.last : items.first)];
      if (row?.context?.mounted ?? false) {
        focusRow(row!);
        return;
      }
      final list = [
        for (final group in _groups.values)
          if (group.context case final row? when row.mounted)
            Scrollable.maybeOf(row)?.position,
      ].nonNulls.firstOrNull;
      if (list == null || frames == 0) return;
      list.jumpTo(last ? list.maxScrollExtent : list.minScrollExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) => seek(frames - 1));
    }

    seek();
    return true;
  }

  // Moves the item keyed [key] by [by], from where it is now.
  void _moveBy(Object key, int by, {bool refocus = false}) {
    final from = _items.indexWhere((i) => _keyOf(i) == key);
    if (from >= 0) _move(from, from + by, refocus: refocus);
  }

  // A handle's press gives the list a recognizer, and the item's long press
  // (round the handle, so told of the press after it) gives it another for
  // the same pointer: the list keeps the second, but the first drives a
  // drag that starts on the handle, so it is disposed after its pointer is
  // up, once its drag has ended.
  void _handleStarted(MultiDragGestureRecognizer recognizer, int pointer) {
    if (!widget.longPressToDrag && !widget.dragWithMouse) return;
    final router = GestureBinding.instance.pointerRouter;
    late final VoidCallback letGo;
    void route(PointerEvent event) {
      if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
      scheduleMicrotask(letGo);
    }

    letGo = () {
      if (!_handleDrags.remove(letGo)) return;
      router.removeRoute(pointer, route);
      recognizer.dispose();
    };
    _handleDrags.add(letGo);
    router.addRoute(pointer, route);
  }

  // What ends the drags that a press on a handle can start.
  final Set<VoidCallback> _handleDrags = {};

  // The key that put an item back, until it comes up.
  LogicalKeyboardKey? _cancelledBy;

  // Escape puts a held item back, wherever the focus is. Only that: a dialog
  // round the list stays open, also while the key is held on.
  KeyEventResult _escape(KeyEvent event) {
    if (_dragging.value && pressesCancel(event)) {
      _cancelledBy = event.logicalKey;
      _putBack();
      return KeyEventResult.handled;
    }
    if (event.logicalKey != _cancelledBy) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    _cancelledBy = null;
    if (!_dragging.value) {
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    }
    return event is KeyUpEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _putBack() {
    if (_holds case final list? when list.mounted) list.cancelReorder();
    // The pointer that held it is still down.
    for (final letGo in _handleDrags.toList()) {
      letGo();
    }
    _dragging.value = false;
  }

  // The moves Flutter's list offers a screen reader on each item, which a
  // browser leaves out.
  Map<CustomSemanticsAction, VoidCallback> _moves(
    BuildContext context,
    int index,
    Object key,
  ) {
    final words = WidgetsLocalizations.of(context);
    final last = widget.items.length - 1;
    void to(int place) =>
        _move(_items.indexWhere((item) => _keyOf(item) == key), place);
    return {
      if (index > 0) ...{
        CustomSemanticsAction(label: words.reorderItemToStart): () => to(0),
        CustomSemanticsAction(label: words.reorderItemUp): () =>
            _moveBy(key, -1),
      },
      if (index < last) ...{
        CustomSemanticsAction(label: words.reorderItemDown): () =>
            _moveBy(key, 1),
        CustomSemanticsAction(label: words.reorderItemToEnd): () => to(last),
      },
    };
  }

  Widget _item(BuildContext context, int index) {
    final item = widget.items[index];
    final key = _keyOf(item);
    final n = widget.items.length;
    final reorder = RawReorderItemDetails(
      index: index,
      count: n,
      handle: (handle) => Focus(
        child: _HandleDragStart(
          index: index,
          started: _handleStarted,
          held: _isHeld,
          child: handle is _ReorderHandle
              ? handle
              : _ReorderHandle(
                  builder: _bareHandle,
                  cursor: widget.mouseCursor,
                  child: handle,
                ),
        ),
      ),
      moveUp: index > 0 ? () => _moveBy(key, -1) : null,
      moveDown: index < n - 1 ? () => _moveBy(key, 1) : null,
      mouseCursor: widget.mouseCursor,
    );
    Widget child = widget.itemBuilder(context, item, reorder);
    if (widget.longPressToDrag || widget.dragWithMouse) {
      child = _ItemDragStart(
        index: index,
        longPress: widget.longPressToDrag,
        mouse: widget.dragWithMouse,
        held: _isHeld,
        child: child,
      );
    }
    return KeyedSubtree(
      key: ValueKey<Object>(key),
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): _MoveIntent(
            -1,
          ),
          SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): _MoveIntent(
            1,
          ),
        },
        child: Actions(
          actions: {
            _MoveIntent: CallbackAction<_MoveIntent>(
              onInvoke: (intent) => _moveBy(key, intent.by, refocus: true),
            ),
          },
          child: Focus(
            focusNode: _groups.putIfAbsent(
              key,
              () => FocusNode(
                debugLabel: 'RawReorderableList item',
                canRequestFocus: false,
                skipTraversal: true,
              ),
            ),
            includeSemantics: false,
            // The moves are on the row's node, so it has a name.
            child: RowName(
              name: widget.labelOf(item),
              child: RawWebSemanticsActions(
                actions: _moves(context, index, key),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The lifted item, with the list's cursor over all of it while it is
  // dragged, so the cursor holds wherever on the item the pointer is and
  // whatever cursors its own parts set. The region lies above the item and
  // lets the pointer through, so its parts still hear it and paint as they
  // did; after the drop, the parts under the pointer decide.
  Widget _proxy(Widget child, int index, Animation<double> animation) =>
      _Lifted(
        drag: _drag,
        gone: _gone,
        child: _lifted(child, index, animation),
      );

  Widget _lifted(Widget child, int index, Animation<double> animation) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      widget.proxyDecorator?.call(child, index, animation) ?? child,
      Positioned.fill(
        child: ListenableBuilder(
          listenable: _dragging,
          builder: (context, _) => MouseRegion(
            opaque: false,
            cursor: _dragging.value
                ? _effectiveMouseCursor(widget.mouseCursor, const {
                    WidgetState.hovered,
                    WidgetState.dragged,
                  })
                : MouseCursor.defer,
          ),
        ),
      ),
    ],
  );

  // The list, with the list's cursor over all of it while an item is
  // dragged: a quick hand takes the pointer past the lifted item before a
  // frame brings the item under it, and the cursor holds over the rows it
  // crosses. Above the rows and letting the pointer through, as the lifted
  // item's; deferring at rest.
  Widget _listCursor(Widget list) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      list,
      Positioned.fill(
        child: ListenableBuilder(
          listenable: _dragging,
          builder: (context, _) => MouseRegion(
            opaque: false,
            cursor: _dragging.value
                ? _effectiveMouseCursor(widget.mouseCursor, const {
                    WidgetState.hovered,
                    WidgetState.dragged,
                  })
                : MouseCursor.defer,
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (_dragging.value && widget.items.length != _count) _lost = _drag;
    _count = widget.items.length;
    final keys = {for (final item in widget.items) _keyOf(item)};
    final gone = [
      for (final e in _groups.entries)
        if (!keys.contains(e.key)) e,
    ];
    for (final e in gone) {
      _groups.remove(e.key);
    }
    if (gone.isNotEmpty) {
      // Their items unmount in this frame; let go of the nodes after.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final e in gone) {
          e.value.dispose();
        }
      });
    }
    return _ReorderDragging(
      notifier: _dragging,
      child: _listCursor(RowEnds(toEnd: _toEnd, child: _list(context))),
    );
  }

  // Counts the drags, so that one that is gone doesn't end the next.
  int _drag = 0;

  // The drag that Flutter's list has let go of: it does so without a word when
  // the number of items changes, and mustn't be told of the drag any more.
  int? _lost;
  // How many items it was last built with; the app may change its list in place.
  int _count = 0;
  bool _isHeld() => _dragging.value && _lost != _drag;

  // Flutter's list, while it holds an item.
  SliverReorderableListState? _holds;

  void _started(int index) {
    final item = _groups[_keyOf(widget.items[index])]?.context;
    _holds = item == null ? null : SliverReorderableList.maybeOf(item);
    _drag++;
    _dragging.value = true;
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_escape)
      ..addEarlyKeyEventHandler(_escape);
  }

  void _ended(int _) {
    _dragging.value = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
  }

  // The lifted item is gone. Flutter's list tells nobody when the system took
  // the finger away.
  void _gone(int drag) {
    if (mounted && drag == _drag && _dragging.value) _ended(0);
  }

  static DragBoundaryDelegate<Rect> _inView(BuildContext context) =>
      StaysInView(
        Scrollable.maybeOf(context),
        DragBoundary.forRectMaybeOf(context),
      );

  Widget _list(BuildContext context) {
    Widget scrolling() => ReorderableList(
      itemCount: widget.items.length,
      shrinkWrap: widget.shrinkWrap,
      controller: widget.controller,
      padding: widget.padding,
      proxyDecorator: _proxy,
      dragBoundaryProvider: _inView,
      onReorderStart: _started,
      onReorderEnd: _ended,
      // The new place counted after the item left, as onReorder's is.
      onReorderItem: _move,
      itemBuilder: _item,
    );
    if (!widget.shrinkWrap || widget.controller != null) return scrolling();
    final page = Scrollable.maybeOf(context);
    if (page == null || page.position.axis != Axis.vertical) {
      return scrolling();
    }
    // In a page that scrolls it is as tall as its items and scrolls nothing
    // itself. An item held at the edge scrolls the nearest scroll view: with
    // none here, the page.
    return LayoutBuilder(
      builder: (context, box) => box.hasBoundedHeight
          ? scrolling()
          : _ListInPage(
              offset: _still,
              slivers: [
                SliverPadding(
                  padding: widget.padding ?? EdgeInsets.zero,
                  sliver: SliverReorderableList(
                    itemCount: widget.items.length,
                    proxyDecorator: _proxy,
                    dragBoundaryProvider: _inView,
                    onReorderStart: _started,
                    onReorderEnd: _ended,
                    onReorderItem: _move,
                    itemBuilder: _item,
                  ),
                ),
              ],
            ),
    );
  }
}

// The lifted item, which tells the list when it is gone.
class _Lifted extends StatefulWidget {
  const _Lifted({required this.drag, required this.gone, required this.child});

  final int drag;
  final void Function(int drag) gone;
  final Widget child;

  @override
  State<_Lifted> createState() => _LiftedState();
}

class _LiftedState extends State<_Lifted> {
  @override
  void dispose() {
    final _Lifted(:drag, :gone) = widget;
    WidgetsBinding.instance.addPostFrameCallback((_) => gone(drag));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Slivers as high as their content, for a list in a page that scrolls.
class _ListInPage extends ShrinkWrappingViewport {
  const _ListInPage({required super.offset, super.slivers})
    : super(clipBehavior: Clip.none);

  @override
  RenderShrinkWrappingViewport createRenderObject(BuildContext context) =>
      _RenderListInPage(
        crossAxisDirection: Viewport.getDefaultCrossAxisDirection(
          context,
          axisDirection,
        ),
        offset: offset,
        clipBehavior: clipBehavior,
      );
}

class _RenderListInPage extends RenderShrinkWrappingViewport {
  _RenderListInPage({
    required super.crossAxisDirection,
    required super.offset,
    required super.clipBehavior,
  });

  // Nor is a row cut for a screen reader, whose frame round it is as wide as
  // the row.
  @override
  Rect? describeSemanticsClip(RenderSliver? child) => null;

  // Who shows something in a page asks the viewport nearest to it, this one,
  // for the page's offset.
  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) {
    final page = RenderAbstractViewport.maybeOf(parent);
    return page == null
        ? super.getOffsetToReveal(target, alignment, rect: rect, axis: axis)
        : page.getOffsetToReveal(target, alignment, rect: rect, axis: axis);
  }
}
