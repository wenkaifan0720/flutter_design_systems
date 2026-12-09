/// A reorderable list, headless: the widgets layer's [ReorderableList]
/// (which gives a screen reader "Move up", "Move down", "Move to start" and
/// "Move to end" on each item) with a handle the item builder places, a long
/// press anywhere on touch, Alt with Up or Down to move the item the keyboard
/// is in (focus stays in it), and each move announced.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'localizations.dart';
import 'pressable.dart';

/// An item's place and moves, as [RawReorderableList.itemBuilder] gets
/// them.
///
/// {@category Layout}
@immutable
class RawReorderItemDetails {
  /// The item's controls; the list makes them.
  const RawReorderItemDetails({
    required this.index,
    required this.count,
    required this.handle,
    required this.moveUp,
    required this.moveDown,
    this.mouseCursor,
  });

  /// The item's position in the list, from 0.
  final int index;

  /// How many items there are.
  final int count;

  /// Wraps a drag handle. Focus it and use Alt+Up or Alt+Down to reorder.
  /// The list's cursor ([RawReorderableList.mouseCursor]) shows over it.
  ///
  /// The handle's visible box gets no states from it; [buildHandle] paints
  /// one from them.
  final Widget Function(Widget handle) handle;

  /// A drag handle ([handle]) whose visible box [builder] paints from its
  /// states, as a [RawButton]'s: [WidgetState.focused] while the keyboard's
  /// focus is on it (Alt+Up or Alt+Down moves the item) and shows,
  /// [WidgetState.hovered] under a pointer, [WidgetState.pressed] while a
  /// pointer holds it down (a drag starting). [child] is passed to
  /// [builder], for a part that doesn't change with the states.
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

  /// Moves it up one; null at the top (a menu's "Move up").
  final VoidCallback? moveUp;

  /// Moves it down one; null at the bottom.
  final VoidCallback? moveDown;

  /// The cursor over its handle: the list's
  /// [RawReorderableList.mouseCursor].
  final MouseCursor? mouseCursor;
}

/// A list of [items] the reader puts in order; [onReorder] gets an item's
/// place `from` and its new place `to` (counted after it left).
///
/// The frame is the design system's. Round the group (clip the list or its
/// card), not the first and last items: an item moves on its own, so an item
/// with rounded corners carries them into the middle of the list, and the
/// item that takes the end's place has square ones. The gap where a lifted item
/// will land is empty space the list opens, with no placeholder in it; the
/// lifted item is [proxyDecorator]'s to paint.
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
  /// A reorderable list of [items].
  const RawReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.keyOf,
    this.proxyDecorator,
    this.longPressToDrag = true,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
    this.movedMessage,
    this.mouseCursor,
  });

  /// The items, in order.
  final List<T> items;

  /// Moves the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// The cursor over an item's drag handle (hovered, focused, pressed) and, while an item is dragged, over its handles and all of the lifted item (dragged); a [WidgetStateMouseCursor] resolves per state.
  /// Null: a grab cursor, and grabbing for the whole drag, as material_ui's ReorderableListView.
  final MouseCursor? mouseCursor;

  /// Paints an item; put its handle in [RawReorderItemDetails.handle].
  final Widget Function(
    BuildContext context,
    T item,
    RawReorderItemDetails reorder,
  )
  itemBuilder;

  /// What a screen reader calls an item.
  final String Function(T item) labelOf;

  /// Tells items apart across moves; null: the item itself.
  final Object Function(T item)? keyOf;

  /// Paints the item under the finger while it is dragged.
  final Widget Function(Widget child, int index, Animation<double> animation)?
  proxyDecorator;

  /// Whether a long press anywhere on an item drags it.
  final bool longPressToDrag;

  /// Whether the list is only as tall as its items.
  final bool shrinkWrap;

  /// Its scroll controller. The caller's, who disposes it; null: the list's
  /// scroll view makes its own.
  final ScrollController? controller;

  /// The space the items are inset by inside the scroll view.
  final EdgeInsetsGeometry? padding;

  /// What a screen reader hears after a move; null:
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
    required super.child,
  });

  final void Function(MultiDragGestureRecognizer recognizer, int pointer)
  started;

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
      started(recognizer, event.pointer);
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

  List<T> get _items => _pending ?? widget.items;

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  @override
  void didUpdateWidget(RawReorderableList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  @override
  void dispose() {
    for (final n in _groups.values) {
      n.dispose();
    }
    _dragging.dispose();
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
    if (!widget.longPressToDrag) return;
    final router = GestureBinding.instance.pointerRouter;
    void route(PointerEvent event) {
      if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
      router.removeRoute(pointer, route);
      scheduleMicrotask(recognizer.dispose);
    }

    router.addRoute(pointer, route);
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
    if (widget.longPressToDrag) {
      child = ReorderableDelayedDragStartListener(index: index, child: child);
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
            child: child,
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
  Widget _proxy(Widget child, int index, Animation<double> animation) => Stack(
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
      child: _listCursor(
        ReorderableList(
          itemCount: widget.items.length,
          shrinkWrap: widget.shrinkWrap,
          controller: widget.controller,
          padding: widget.padding,
          proxyDecorator: _proxy,
          onReorderStart: (_) => _dragging.value = true,
          onReorderEnd: (_) => _dragging.value = false,
          // The new place counted after the item left, as onReorder's is.
          onReorderItem: _move,
          itemBuilder: _item,
        ),
      ),
    );
  }
}
