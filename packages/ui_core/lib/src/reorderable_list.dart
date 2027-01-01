/// A list whose items the user can put in another order.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'drag_area.dart';
import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/drag_page.dart';
import 'internal/dragging.dart';
import 'internal/key_owner.dart';
import 'internal/reorder_drag.dart';
import 'internal/row_actions.dart';
import 'internal/row_ends.dart';
import 'localizations.dart';
import 'motion.dart';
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
  /// Alt+Up and Alt+Down move the item. In a [RawDragArea] Space or Enter on it
  /// takes the item.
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
/// In a [RawDragArea] the items also go to its other targets, such as a folder
/// or a bin, and with the keyboard Alt+Enter takes one.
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
    this.feedbackBuilder,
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

  /// Builds what goes along under the pointer as an item is moved, at most as large
  /// as the item, such as a small card with its name.
  ///
  /// Null shows the item itself in its [proxyDecorator]. Outside the list, in a
  /// [RawDragArea], it is no wider than 240, so that a folder under it is seen.
  final Widget Function(BuildContext context, RawDrag<T> drag)? feedbackBuilder;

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
      ..add(ObjectFlagProperty.has('feedbackBuilder', feedbackBuilder))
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
// drop), for its handles' cursors.
class _ReorderDragging extends InheritedNotifier<ValueNotifier<bool>> {
  const _ReorderDragging({required super.notifier, required super.child});

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_ReorderDragging>()
          ?.notifier
          ?.value ??
      false;
}

// The item that goes along with a mouse which holds it by its handle: the pointer
// stays on that.
class _HeldByHandle extends InheritedWidget {
  const _HeldByHandle({required this.isHovered, required super.child});

  final bool isHovered;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HeldByHandle>()?.isHovered ??
      false;

  @override
  bool updateShouldNotify(_HeldByHandle old) => isHovered != old.isHovered;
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
      if (_hovered || _HeldByHandle.of(context)) WidgetState.hovered,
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

// A handle. Flutter's own type, by which apps find it in their tests.
class _DragHandle extends ReorderableDragStartListener {
  const _DragHandle({
    required super.index,
    required this.onPointerDown,
    required super.child,
  });

  final PointerDownEventListener onPointerDown;

  @override
  Widget build(BuildContext context) =>
      Listener(onPointerDown: onPointerDown, child: child);
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);

  final int by;
}

// An item that is held.
class _HeldItem<T extends Object> extends DraggedThing implements NearSpot {
  _HeldItem(
    this.list,
    this.item,
    this.key,
    this.index, {
    required this.items,
    required this.themes,
    required this.constraints,
    this.isHovered = false,
    this.view,
    required super.byKeys,
  }) : to = index,
       keys = {
         key,
         for (final item in items)
           if (item is T) list._keyOf(item),
       };

  final _RawReorderableListState<T> list;
  final T item;
  final Object key;

  @override
  final List<Object> items;

  @override
  Object get taken => item;

  // The items that go along, this one too.
  final Set<Object> keys;

  // Those of the list, where the page draws the item.
  final CapturedThemes? themes;

  // What the item was laid out with.
  final BoxConstraints constraints;

  // A mouse holds it by its handle.
  final bool isHovered;

  // What keeps it from going past the edge of a list on its own.
  final StaysInView? view;

  // Where the app's list has it, and where it would go: the place it has then.
  // Null while it is over another place of the page.
  int index;
  int? to;

  // It is over another place of the page, outside the list.
  bool isOut = false;

  // The order the app was asked for, and whether it has it.
  List<Object>? asked;
  bool isArranged = false;

  @override
  MouseCursor get cursor => _effectiveMouseCursor(
    list.widget.mouseCursor,
    const {WidgetState.hovered, WidgetState.dragged},
  );

  @override
  RawMotion get motion => dragGoesBack;

  @override
  RawMotion get lifts =>
      const RawMotion.timed(duration: _glides, curve: Curves.linear);

  // In a list on its own it is back at once.
  @override
  bool get fliesBack => list._page != null;

  // A list on its own lets it go up and down.
  @override
  Offset within(Offset corner) {
    final view = this.view;
    if (view == null) return corner;
    return view
        .nearestPositionWithinBoundary(
          Offset(_left ??= corner.dx, corner.dy) & size,
        )
        .topLeft;
  }

  double? _left;

  @override
  RenderBox? get home => list._rows[key]?.box;

  @override
  Widget build(BuildContext context, Animation<double> lift) {
    final feedback = list.widget.feedbackBuilder;
    final shown = feedback == null
        ? MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: _HeldByHandle(
              isHovered: isHovered,
              child: _withWidth(
                Builder(
                  builder: (context) => list._lifted(context, this, lift),
                ),
              ),
            ),
          )
        : HeldWhere(
            dragging: list._dragging,
            child: Builder(
              builder: (context) => feedback(
                context,
                RawDrag(taken: item, items: [...items.whereType<T>()]),
              ),
            ),
          );
    return themes?.wrap(shown) ?? shown;
  }

  // As wide as in the list, and narrower outside it: a folder under it is seen.
  // The pointer stays on what it holds.
  Widget _withWidth(Widget child) {
    Widget wide(double width, Widget child) => OverflowBox(
      minWidth: width,
      maxWidth: width,
      minHeight: constraints.minHeight,
      maxHeight: constraints.maxHeight,
      alignment: FractionalOffset(size.width > 0 ? grab.dx / size.width : 0, 0),
      child: child,
    );
    final page = list._page, whole = size.width;
    if (page == null || whole <= _narrow) return wide(whole, child);
    return ListenableBuilder(
      listenable: page,
      builder: (context, child) => TweenAnimationBuilder(
        tween: Tween(end: landing || list._hasSpot ? whole : _narrow),
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 150)
            : Duration.zero,
        curve: Curves.easeOut,
        builder: (context, width, child) => wide(width, child!),
        child: child,
      ),
      child: child,
    );
  }

  @override
  DragSpot? spotNear(Offset at) => list._isNear(at) ? list : null;

  @override
  void changed() => list._heldChanged(this);

  @override
  void putBack() {
    list._page?.end(this);
    list._putBack(this);
  }

  @override
  void released() {
    list._page?.end(this);
    list._letGo();
  }

  @override
  bool settle({required bool putBack}) => list._settle(this, putBack: putBack);

  @override
  void reveal() {
    if (byKeys) bringIntoView(home);
  }
}

// How long the items take to make room for a held one.
const Duration _glides = Duration(milliseconds: 250);

// How wide an item goes along outside the list.
const double _narrow = 240;

// How far beside the list a held item still goes into it, in a page where nothing
// else is there.
const double _near = 24;

class _RawReorderableListState<T extends Object>
    extends State<RawReorderableList<T>>
    with TickerProviderStateMixin
    implements DragSpot {
  // Each item's focus group, by its key, so a moved item gets focus back.
  final Map<Object, FocusNode> _groups = {};
  // The items that are built, by key.
  final Map<Object, _RowState<T>> _rows = {};

  // Whether an item is dragged: set as it lifts, cleared as it drops.
  final ValueNotifier<bool> _isDragged = ValueNotifier<bool>(false);
  // The order after a move the parent has not rebuilt with yet, so a
  // second move in the same frame (a held key) starts from it.
  List<T>? _pending;

  // The offset of a list with no scroll view of its own.
  final ViewportOffset _still = ViewportOffset.zero();

  // What carries the items: the page round the list, else its own.
  DragPage? _page;
  Dragging? _own;
  Dragging get _dragging =>
      _page?.dragging ??
      (_own ??= Dragging(this, vsync: this, targetAt: (_) => this));

  // The keys as the list was built last; the app may change its list in place.
  List<Object> _order = const [];

  List<T> get _items => _pending ?? widget.items;

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  // The held item.
  _HeldItem<T>? get _held => switch (_dragging.held) {
    final _HeldItem<T> held when identical(held.list, this) => held,
    _ => null,
  };

  // The items as shown: one that the keyboard holds stands where it would go.
  List<T> get _shown {
    final held = _held, to = held?.to;
    if (held == null || !held.byKeys || held.landing) return widget.items;
    if (to == null || to == held.index) return widget.items;
    return _with(held.index, to);
  }

  List<T> _with(int from, int to) {
    final items = [...widget.items];
    return items..insert(math.min(to, items.length - 1), items.removeAt(from));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = DragPageScope.maybeOf(context);
    if (!identical(page, _page)) {
      _own?.dispose();
      _own = null;
      _page?.removeSpot(this);
      _page = page?..spots.add(this);
    }
    if (page == null) _dragging.letGoIfHidden();
  }

  @override
  void didUpdateWidget(RawReorderableList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  @override
  void dispose() {
    if (_held case final held? when _page != null) {
      final page = _page!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!page.state.mounted || !identical(page.dragging.held, held)) return;
        page.dragging.letGo();
      });
    }
    _page?.removeSpot(this);
    _own?.dispose();
    for (final n in _groups.values) {
      n.dispose();
    }
    _isDragged.dispose();
    _still.dispose();
    super.dispose();
  }

  void _move(int from, int to, {bool refocus = false, bool isTold = true}) {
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
    if (isTold) {
      rawAnnounce(
        context,
        (widget.movedMessage ??
            RawWidgetsLocalizations.of(context)
                .reorderableListMovedMessage)(label, target + 1, n),
      );
    }
    if (refocus) _keepFocus(_keyOf(item));
  }

  // The focus stays on what it is on in the item, though that is built anew.
  void _keepFocus(Object key) {
    final group = _groups[key];
    final focused = _focusedIn(group);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusIn(group, focused),
    );
  }

  int _focusedIn(FocusNode? group) =>
      (group?.traversalDescendants.toList() ?? const <FocusNode>[]).indexWhere(
        (node) => node.hasPrimaryFocus,
      );

  void _focusIn(FocusNode? group, int focused) {
    if (!mounted || group == null || group.context == null) return;
    final next = group.traversalDescendants.toList();
    if (next.isNotEmpty) {
      next[focused.clamp(0, next.length - 1)].requestFocus();
    }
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

  // The moves of an item for a screen reader. A browser leaves them out, so it
  // has them in a menu.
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
      if (_page != null)
        CustomSemanticsAction(
          label: RawWidgetsLocalizations.of(context).boardPickUpLabel,
        ): () =>
            _pickUp(key),
    };
  }

  // -- With a pointer ----------------------------------------------------

  // The pointer that went down on a handle. That hears it before the item round
  // it does.
  int? _onHandle;

  void _pointerDown(
    Object key,
    PointerDownEvent event, {
    bool byHandle = false,
  }) {
    if (!byHandle && _onHandle == event.pointer) return;
    if (byHandle) _onHandle = event.pointer;
    if (event.buttons != kPrimaryButton || (_dragging.held?.landing == false)) {
      return;
    }
    final isMouse = event.kind == PointerDeviceKind.mouse;
    final atOnce = byHandle || widget.dragWithMouse && isMouse;
    if (!atOnce && !widget.longPressToDrag) return;
    _dragging.pointerDown(
      event,
      key: key,
      rest: byHandle ? Duration.zero : kLongPressTimeout,
      mouseRests: !atOnce,
      take: (position) =>
          _pickUpAt(key, position, isHovered: byHandle && isMouse),
    );
  }

  Drag? _pickUpAt(Object key, Offset position, {required bool isHovered}) {
    final row = _rows[key], box = row?.box;
    final index = widget.items.indexWhere((item) => _keyOf(item) == key);
    if (!mounted || box == null || index < 0) return null;
    // The one before is still on its way.
    if (_dragging.held?.landing ?? false) _dragging.land();
    if (_dragging.held != null) return null;
    final page = _page, list = Scrollable.maybeOf(row!.context);
    final held = _hold(
      index,
      byKeys: false,
      isHovered: isHovered,
      constraints: box.constraints,
      view: page == null
          ? StaysInView(list, DragBoundary.forRectMaybeOf(row.context))
          : null,
    )..size = box.size;
    final corner = box.localToGlobal(Offset.zero);
    if (page != null) {
      return page.takeAt(held, corner: corner, pointer: position);
    }
    final drag = _dragging.takeAt(held, corner: corner, pointer: position);
    if (list == null) return drag;
    return ScrollsAtEdges(
      drag,
      list,
      held: () => identical(_dragging.held, held) && !held.landing,
      onScrolled: _dragging.follow,
    );
  }

  // The item at [index] in hand, with what goes along: all that is selected in
  // the page, if it is.
  _HeldItem<T> _hold(
    int index, {
    required bool byKeys,
    bool isHovered = false,
    BoxConstraints constraints = const BoxConstraints(),
    StaysInView? view,
  }) {
    final page = _page, item = widget.items[index], key = _keyOf(item);
    final selected = page?.selected ?? const <Object>[];
    final isSelected = selected.any(
      (other) => other is T && _keyOf(other) == key,
    );
    return _HeldItem<T>(
      this,
      item,
      key,
      index,
      items: List.unmodifiable(isSelected ? selected : [item]),
      themes: page == null
          ? null
          : InheritedTheme.capture(from: context, to: page.state.context),
      constraints: constraints,
      isHovered: isHovered,
      view: view,
      byKeys: byKeys,
    );
  }

  // The item as it goes along under a pointer.
  Widget _lifted(
    BuildContext context,
    _HeldItem<T> held,
    Animation<double> lift,
  ) {
    final index = math.min(held.index, widget.items.length - 1);
    final child = _ReorderDragging(
      notifier: _isDragged,
      child: widget.itemBuilder(
        context,
        held.item,
        _detailsOf(held.key, math.max(0, index)),
      ),
    );
    return widget.proxyDecorator?.call(child, index, lift) ?? child;
  }

  // Whether the list is meant at [at], where nothing else is: a little beside it
  // too.
  bool _isNear(Offset at) => _rect?.inflate(_near).contains(at) ?? false;

  Rect? get _rect => mounted
      ? rectInView(switch (context.findRenderObject()) {
          final RenderBox box => box,
          _ => null,
        })
      : null;

  // The held item takes the place of each that it has passed: whose middle its
  // lower edge is below on the way down, or its upper edge above on the way up.
  @override
  void aim(DraggedThing thing, double seconds) {
    final held = _held;
    if (held == null || !identical(held, thing)) return;
    held.isOut = false;
    final top = _dragging.corner.dy, bottom = top + held.size.height;
    var to = held.index;
    for (final row in _rows.values) {
      final middle = row.middle, index = row.widget.index;
      if (middle == null || index == held.index) continue;
      if (index > held.index) {
        if (middle <= bottom) to = math.max(to, index);
      } else if (middle >= top) {
        to = math.min(to, index);
      }
    }
    _goTo(held, to);
  }

  void _goTo(_HeldItem<T> held, int? to) {
    if (to == held.to) return;
    held.to = to;
    _makeRoom();
  }

  // The items glide to where they leave room for the held one.
  void _makeRoom({bool glides = true}) {
    final isSeen = glides && RawMotionScope.of(context) == RawMotionMode.full;
    for (final row in _rows.values) {
      row.moveTo(_offsetOf(row.widget.index), glides: isSeen);
    }
  }

  // How far from its place the item at [index] is drawn.
  double _offsetOf(int index) {
    final held = _held;
    if (held == null || held.byKeys || held.landing) return 0;
    final to = held.to, high = held.size.height;
    if (index > held.index) return to == null || index <= to ? -high : 0;
    return to != null && index < held.index && index >= to ? high : 0;
  }

  // The item was taken, or is home.
  void _heldChanged(_HeldItem<T> held) {
    if (!mounted) return;
    _isDragged.value = identical(_held, held) && !held.byKeys && !held.landing;
    // With the keyboard the items themselves change places.
    held.byKeys ? setState(() {}) : _rows[held.key]?.changed();
  }

  // -- In a page with other places ---------------------------------------

  @override
  bool takes(DraggedThing thing) =>
      thing is _HeldItem<T> && identical(thing.list, this);

  // The keyboard brings it back: to where it was taken.
  @override
  void enter(DraggedThing thing, DragStep step) => setState(() {
    final held = thing as _HeldItem<T>;
    held
      ..isOut = false
      ..to = held.index;
  });

  @override
  void leave(DraggedThing thing) {
    final held = _held;
    if (!mounted || held == null || !identical(held, thing) || held.landing) {
      return;
    }
    held.isOut = true;
    if (held.byKeys) {
      // It stays, as that is where the keys go.
      setState(() => held.to = held.index);
      return;
    }
    if (!_hasSpot) _goTo(held, null);
  }

  // Whether the held item is over the list, or a place in the list itself: that
  // would move away from under the pointer if the items closed up.
  bool get _hasSpot => switch (_page?.spot) {
    final spot? when identical(spot, this) => true,
    DragSpot(:final context) when context.mounted => identical(
      context.findAncestorStateOfType<_RawReorderableListState<T>>(),
      this,
    ),
    _ => false,
  };

  int? _stepFrom(_HeldItem<T> held, DragStep step) {
    final to = switch (step) {
      DragStep.down || DragStep.next => (held.to ?? held.index) + 1,
      DragStep.up || DragStep.last => (held.to ?? held.index) - 1,
      _ => -1,
    };
    return to < 0 || to >= widget.items.length ? null : to;
  }

  @override
  bool step(DraggedThing thing, DragStep step) {
    final held = thing as _HeldItem<T>, to = _stepFrom(held, step);
    if (to == null) return false;
    final passed = _rows[_keyOf(_shown[to])], mine = _rows[held.key];
    final isDown = to > (held.to ?? held.index);
    setState(() => held.to = to);
    final high = passed?.box?.size.height, own = mine?.box?.size.height;
    if (RawMotionScope.of(context) != RawMotionMode.full) return true;
    if (high == null || own == null) return true;
    // Both are drawn where they were, and glide from there.
    passed!.layoutMoved(isDown ? -own : own);
    mine!.layoutMoved(isDown ? high : -high);
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) {
    final held = thing as _HeldItem<T>;
    final to = enters ? held.index : _stepFrom(held, step);
    return to == null ? null : _labelOf(to);
  }

  String _labelOf(int place) =>
      RawWidgetsLocalizations.of(context)
          .positionLabel(place + 1, widget.items.length);

  @override
  String get placeLabel => switch (_held?.to) {
    final to? => _labelOf(to),
    null => '',
  };

  @override
  Rect? get placeRect => rectInView(_rows[_held?.key]?.box);

  @override
  void reveal() => bringIntoView(_rows[_held?.key]?.box);

  @override
  bool? get hasScrolled => null;

  // What had the focus in the item as the keyboard took it.
  int _hadFocus = 0;

  void _pickUp(Object key) {
    final page = _page;
    final index = widget.items.indexWhere((item) => _keyOf(item) == key);
    if (page == null || index < 0 || page.dragging.held != null) return;
    final group = _groups[key]!;
    _hadFocus = _focusedIn(group);
    // The keys are for the item, and not for a button in it.
    group
      ..canRequestFocus = true
      ..requestFocus();
    final held = _hold(index, byKeys: true);
    page.take(held, label: widget.labelOf(held.item), at: this);
  }

  // The focus left an item that the keyboard holds: it is put down.
  void _focusChanged(Object key) {
    bool isLeft() {
      final held = _held;
      return held != null &&
          held.byKeys &&
          !held.landing &&
          held.key == key &&
          !(_groups[key]?.hasFocus ?? true);
    }

    if (!isLeft()) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && isLeft()) _dragging.put(_held!, commit: true);
      })
      ..ensureVisualUpdate();
  }

  KeyEventResult _key(Object key, KeyEvent event) {
    final page = _page, held = _held;
    if (page == null) return KeyEventResult.ignored;
    if (held != null && held.byKeys && held.key == key) {
      return page.key(held, event);
    }
    if (!takesWithAltEnter(event) || isTextFocused) {
      return KeyEventResult.ignored;
    }
    _pickUp(key);
    return KeyEventResult.handled;
  }

  // Nothing else happens with these on a handle.
  KeyEventResult _handleKey(Object key, FocusNode node, KeyEvent event) {
    final pressed = event.logicalKey;
    if (_page == null ||
        event is! KeyDownEvent ||
        !node.hasPrimaryFocus ||
        isShortcutHeld ||
        pressed != LogicalKeyboardKey.space &&
            pressed != LogicalKeyboardKey.enter &&
            pressed != LogicalKeyboardKey.numpadEnter) {
      return KeyEventResult.ignored;
    }
    _pickUp(key);
    return KeyEventResult.handled;
  }

  // -- Putting down ------------------------------------------------------

  @override
  bool put(DraggedThing thing) {
    final held = _held, to = held?.to;
    if (held == null || !identical(held, thing) || to == null) return false;
    _isDragged.value = false;
    final keys = [for (final item in widget.items) _keyOf(item)];
    // The first item behind the place that stays.
    final behind = [
      for (final key in keys)
        if (key != held.key) key,
    ].skip(to).where((key) => !held.keys.contains(key)).firstOrNull;
    if (held.keys.length == 1) {
      _move(held.index, to);
    } else {
      // All that goes along, each counted after the one before.
      for (final key in keys.where(held.keys.contains)) {
        final now = [for (final item in _items) _keyOf(item)];
        final from = now.indexOf(key);
        now.removeAt(from);
        final at = behind == null ? now.length : now.indexOf(behind);
        _move(from, at, isTold: key == held.key);
      }
    }
    held.asked = [for (final item in _items) _keyOf(item)];
    return true;
  }

  // It goes back to its place, and the items close up again.
  void _putBack(_HeldItem<T> held) {
    if (!mounted) return;
    _isDragged.value = false;
    held.to = held.index;
    held.byKeys ? setState(() {}) : _makeRoom();
  }

  // Nothing is held any more.
  void _letGo() {
    if (!mounted) return;
    _isDragged.value = false;
    for (final row in _rows.values) {
      row.moveTo(0, glides: false);
    }
  }

  // Once the app has built with a move or let it be: says where the item is.
  bool _settle(_HeldItem<T> held, {required bool putBack}) {
    if (!mounted) return false;
    final isHere = _order.contains(held.key), there = _page?.placedAt;
    if (!held.isArranged) _makeRoom();
    final words = RawWidgetsLocalizations.of(context);
    if (held.isOut && !putBack && there != null) {
      _dragging.say([words.boardPutDownLabel, there].join(words.listSeparator));
    } else if (putBack && _page != null) {
      _dragging.say(words.boardPutBackLabel);
    }
    if (held.byKeys) {
      final group = _groups[held.key];
      if (group != null) {
        final had = group.hasPrimaryFocus;
        // Once the item is built as it was.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (had) _focusIn(group, _hadFocus);
          group.canRequestFocus = false;
        });
      } else if (widget.items.isNotEmpty) {
        // It went with the focus: on to the one that stands there now.
        final at = math.min(held.index, widget.items.length - 1);
        _focusIn(_groups[_keyOf(widget.items[at])], _hadFocus);
      }
    }
    return isHere;
  }

  // The list is built with other items, or the same in another order.
  void _arrange(List<Object> keys) {
    if (listEquals(keys, _order)) return;
    final count = _order.length;
    _order = keys;
    final held = _held;
    if (held == null) return;
    final index = keys.indexOf(held.key);
    if (held.landing) {
      held
        ..isArranged = true
        ..index = index < 0 ? held.index : index
        ..to = index < 0 ? null : index;
      // Where the items have made room for it they are now.
      final isAsked = index < 0 || listEquals(keys, held.asked);
      for (final row in _rows.values) {
        isAsked ? row.layoutMoved(row.offset) : row.moveTo(0, glides: false);
      }
      return;
    }
    if (index < 0 || keys.length != count) {
      // It isn't held any more.
      _loseHeld(held);
      return;
    }
    held
      ..index = index
      ..to = held.to == null || held.byKeys ? held.to : index;
    if (_dragging.follows) _dragging.follow();
  }

  void _loseHeld(_HeldItem<T> held) {
    final page = _page;
    if (page == null) return _dragging.letGo();
    // The others in the page may be built already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!page.state.mounted || !identical(page.dragging.held, held)) return;
      page.dragging.letGo();
      held.changed();
    });
  }

  // -- The items ---------------------------------------------------------

  RawReorderItemDetails _detailsOf(Object key, int index) {
    final n = widget.items.length;
    return RawReorderItemDetails(
      index: index,
      count: n,
      handle: (handle) => Focus(
        onKeyEvent: (node, event) => _handleKey(key, node, event),
        child: _DragHandle(
          index: index,
          onPointerDown: (event) => _pointerDown(key, event, byHandle: true),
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
  }

  Widget _item(BuildContext context, int index) {
    final item = _shown[index];
    final key = _keyOf(item);
    final page = _page, held = _held;
    final isHeld = held != null && held.byKeys && held.key == key;
    Widget child = widget.itemBuilder(context, item, _detailsOf(key, index));
    if (widget.longPressToDrag || widget.dragWithMouse) {
      child = Listener(
        onPointerDown: (event) => _pointerDown(key, event),
        child: child,
      );
    }
    if (isHeld) {
      child =
          widget.proxyDecorator?.call(child, index, _dragging.lift) ?? child;
    }
    final moves = _moves(context, index, key);
    return _Row<T>(
      key: ValueKey<Object>(key),
      list: this,
      itemKey: key,
      index: index,
      child: Semantics(
        container: true,
        child: HeldSemantics(
          page: isHeld && !held.landing ? page : null,
          actions: isHeld ? const {} : moves,
          child: Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.arrowUp, alt: true):
                  _MoveIntent(-1),
              SingleActivator(LogicalKeyboardKey.arrowDown, alt: true):
                  _MoveIntent(1),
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
                  )..addListener(() => _focusChanged(key)),
                ),
                onKeyEvent: (_, event) => _key(key, event),
                includeSemantics: false,
                // The moves are on the row's node, so it has a name.
                child: RowName(
                  name: widget.labelOf(item),
                  child: RawWebSemanticsActions(
                    actions: isHeld ? const {} : moves,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = [for (final item in widget.items) _keyOf(item)];
    _arrange(order);
    final keys = order.toSet();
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
    final list = NotificationListener<ScrollUpdateNotification>(
      onNotification: (_) {
        if (_dragging.follows) _dragging.follow();
        return false;
      },
      child: RowEnds(toEnd: _toEnd, child: _list(context)),
    );
    return _ReorderDragging(
      notifier: _isDragged,
      child: _page == null
          ? DragLayer(dragging: _dragging, useRootOverlay: false, child: list)
          : MetaData(
              metaData: this,
              behavior: HitTestBehavior.translucent,
              child: list,
            ),
    );
  }

  Widget _list(BuildContext context) {
    final places = {
      for (final (index, item) in _shown.indexed) _keyOf(item): index,
    };
    final rows = SliverPadding(
      padding: widget.padding ?? EdgeInsets.zero,
      sliver: SliverList.builder(
        itemCount: widget.items.length,
        findChildIndexCallback: (key) =>
            key is ValueKey<Object> ? places[key.value] : null,
        itemBuilder: _item,
      ),
    );
    Widget scrolling() => CustomScrollView(
      shrinkWrap: widget.shrinkWrap,
      controller: widget.controller,
      slivers: [rows],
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
          : _ListInPage(offset: _still, slivers: [rows]),
    );
  }
}

// An item in its place, or the room that it leaves while a pointer holds it. The
// others glide aside for that.
class _Row<T extends Object> extends StatefulWidget {
  const _Row({
    required ValueKey<Object> super.key,
    required this.list,
    required this.itemKey,
    required this.index,
    required this.child,
  });

  final _RawReorderableListState<T> list;
  final Object itemKey;
  final int index;
  final Widget child;

  @override
  State<_Row<T>> createState() => _RowState<T>();
}

class _RowState<T extends Object> extends State<_Row<T>>
    with SingleTickerProviderStateMixin {
  // How far from its place it is drawn, and the way from there to [_to].
  late final ValueNotifier<double> _offset;
  late double _from, _to;
  AnimationController? _glide;

  @override
  void initState() {
    super.initState();
    _from = _to = widget.list._offsetOf(widget.index);
    _offset = ValueNotifier(_to);
    widget.list._rows[widget.itemKey] = this;
  }

  @override
  void didUpdateWidget(_Row<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final list = widget.list;
    if (oldWidget.index == widget.index || !list._dragging.follows) return;
    moveTo(list._offsetOf(widget.index), glides: false);
  }

  @override
  void dispose() {
    final rows = widget.list._rows;
    if (identical(rows[widget.itemKey], this)) rows.remove(widget.itemKey);
    _glide?.dispose();
    _offset.dispose();
    super.dispose();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  RenderBox? get box => switch (mounted ? context.findRenderObject() : null) {
    final RenderBox box when box.attached && box.hasSize => box,
    _ => null,
  };

  // Where its middle is in the view, once it is in its place.
  double? get middle => switch (box) {
    final box? => box.localToGlobal(Offset(0, box.size.height / 2)).dy,
    null => null,
  };

  // How far from its place it is, once it glides no more.
  double get offset => _to;

  void moveTo(double to, {required bool glides}) {
    if (glides && to == _to) return;
    _from = glides ? _offset.value : to;
    _to = to;
    _go();
  }

  // Its place is [by] farther down: it is drawn where it was, and glides there.
  void layoutMoved(double by) {
    _from = _offset.value - by;
    _to = 0;
    _go();
  }

  void _go() {
    _offset.value = _from;
    if (_from == _to) {
      _glide?.stop();
      return;
    }
    (_glide ??= AnimationController(
      vsync: this,
      duration: _glides,
    )..addListener(_draw)).forward(from: 0);
  }

  void _draw() => _offset.value =
      _from + (_to - _from) * Curves.easeInOut.transform(_glide!.value);

  @override
  Widget build(BuildContext context) {
    final held = widget.list._held;
    if (held != null && !held.byKeys && held.key == widget.itemKey) {
      return SizedBox(height: held.size.height);
    }
    return ValueListenableBuilder(
      valueListenable: _offset,
      builder: (context, offset, child) =>
          Transform.translate(offset: Offset(0, offset), child: child),
      child: widget.child,
    );
  }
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
