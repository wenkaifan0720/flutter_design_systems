/// A board with columns of cards that can be moved with the mouse, a finger or
/// the keyboard ([RawBoard]).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart' show RawPaintsNothing;
import 'drag_area.dart';
import 'haptics.dart';
import 'internal/drag_page.dart';
import 'internal/dragging.dart';
import 'internal/option_list.dart' show RawRowReveal;
import 'internal/own_place.dart';
import 'last_picture.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';

/// A column of a [RawBoard], with its cards.
///
/// {@category Data display}
@immutable
class RawBoardColumn<T extends Object> {
  /// A column with [items] and the heading [label].
  const RawBoardColumn({
    required this.id,
    required this.label,
    required this.items,
    this.labelWidget,
    this.trailing,
    this.top,
  });

  /// Tells the columns apart; different for each.
  final Object id;

  /// The heading, and the column's name for a screen reader.
  final String label;

  /// The cards, from top to bottom.
  final List<T> items;

  /// Shown in place of [label]; null shows [label].
  final Widget? labelWidget;

  /// Shown at the end of the heading, such as a button that adds a card; null
  /// for none.
  final Widget? trailing;

  /// Shown above the first card, such as a field for a new card; null for none.
  /// It scrolls with the cards, and the column scrolls to it when it appears.
  final Widget? top;
}

/// A place on a [RawBoard]: a column, and a place in it.
///
/// {@category Data display}
@immutable
class RawBoardPlace {
  /// The place [index] in the column whose id is [column].
  const RawBoardPlace(this.column, this.index);

  /// The column's [RawBoardColumn.id].
  final Object column;

  /// The place in the column, from 0.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is RawBoardPlace && other.column == column && other.index == index;

  @override
  int get hashCode => Object.hash(column, index);

  @override
  String toString() => 'RawBoardPlace($column, $index)';
}

/// The move of a card in a [RawBoard]: remove [item] at [from], then insert it
/// at [to].
///
/// {@category Data display}
@immutable
class RawBoardMove<T extends Object> {
  /// The move of [item] from [from] to [to].
  const RawBoardMove({
    required this.item,
    required this.from,
    required this.to,
  });

  /// The card.
  final T item;

  /// Where the card is now.
  final RawBoardPlace from;

  /// Where the card goes, counted without the card itself: the index for
  /// `List.insert` after `List.removeAt`.
  final RawBoardPlace to;

  @override
  bool operator ==(Object other) =>
      other is RawBoardMove<T> &&
      other.item == item &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(item, from, to);

  @override
  String toString() => 'RawBoardMove($item, $from → $to)';
}

/// What [RawBoard.itemBuilder] gets to draw a card.
///
/// {@category Data display}
@immutable
class RawBoardItemDetails {
  /// Made by the [RawBoard].
  const RawBoardItemDetails({
    required this.place,
    required this.states,
    required this.lift,
    this.pickUp,
  });

  /// Where the card is, or where it would go while it is dragged.
  final RawBoardPlace place;

  /// The card's states: hovered, focused (by the keyboard), pressed, and
  /// dragged while it is picked up with a pointer or a key.
  final Set<WidgetState> states;

  /// From 0 to 1 as the card is picked up, and back to 0 as it is put down,
  /// such as for its shadow.
  final Animation<double> lift;

  /// Picks up the card with the pointer that is down on it, for a gesture of the
  /// design system's own, such as a hold that opens a menu first
  /// ([RawBoard.touchDrags]). Null if the cards don't move.
  ///
  /// The board then follows that pointer itself, so the gesture may end there.
  /// Without a pointer on the card it does nothing.
  final VoidCallback? pickUp;

  /// Whether the card is picked up.
  bool get isDragged => states.contains(WidgetState.dragged);
}

/// What [RawBoard.columnBuilder] gets to draw a column.
///
/// {@category Data display}
@immutable
class RawBoardColumnDetails<T extends Object> {
  /// Made by the [RawBoard].
  const RawBoardColumnDetails({
    required this.column,
    required this.index,
    required this.count,
    required this.isTarget,
  });

  /// The column.
  final RawBoardColumn<T> column;

  /// The column's place on the board, from 0.
  final int index;

  /// The number of cards. A card that is dragged counts in the column it is
  /// over.
  final int count;

  /// Whether a card is dragged over the column.
  final bool isTarget;
}

/// Builds a card.
///
/// {@category Data display}
typedef RawBoardItemBuilder<T extends Object> = Widget Function(
  BuildContext context,
  T item,
  RawBoardItemDetails details,
);

/// Builds a column: its heading, and below it the scrolling [cards] in an
/// [Expanded].
///
/// {@category Data display}
typedef RawBoardColumnBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawBoardColumnDetails<T> column,
  Widget cards,
);

// How long a finger rests before it drags, and how near an edge, and how fast,
// a held card moves the board on.
const Duration _rest = Duration(milliseconds: 230);
const double _columnEdge = 44, _columnSpeed = 660;
const double _boardEdge = 46, _boardSpeed = 720;

/// A board with columns of cards, which people can move in a column or to
/// another one. In a [RawDragArea] its cards go to the other places of the page
/// too.
///
/// [onMove] says where a card was put; change your lists and rebuild, or the
/// card goes back. With the keyboard, Space picks up a card and puts it down,
/// the arrow keys move it, and Escape puts it back.
///
/// It needs a height, so put it in an [Expanded] or a [SizedBox]. Give it a
/// [PageStorageKey] to keep its scroll position.
///
/// ```dart
/// RawBoard<String>(
///   columns: const [
///     RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
///     RawBoardColumn(id: 'done', label: 'Done', items: []),
///   ],
///   labelOf: (item) => item,
///   itemBuilder: (context, item, details) => Text(item),
///   columnBuilder: (context, column, cards) => Column(
///     children: [
///       Text(column.column.label),
///       Expanded(child: cards),
///     ],
///   ),
///   onMove: (move) {},
/// )
/// ```
///
/// {@category Recipes}
/// {@category Data display}
class RawBoard<T extends Object> extends StatefulWidget {
  /// A board with [columns].
  const RawBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    required this.columnBuilder,
    this.slotBuilder,
    this.feedbackBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.actionsOf,
    this.touchDrags = true,
    this.useRootOverlay = false,
    this.columnWidth = 272,
    this.columnSpacing = 12,
    this.itemSpacing = 8,
    this.padding = EdgeInsets.zero,
    this.itemsPadding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.moveStep,
    this.motion = const RawMotion.timed(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    ),
  }) : assert(columnWidth > 0);

  /// The columns, in reading order. A new one opens its width and one that goes
  /// closes it; what is on the screen stays there or glides aside.
  final List<RawBoardColumn<T>> columns;

  /// Returns the name of a card, for a screen reader: "Picked up, Order paper, To
  /// do, 2 of 5".
  final String Function(T item) labelOf;

  /// Builds a card.
  final RawBoardItemBuilder<T> itemBuilder;

  /// Builds a column.
  final RawBoardColumnBuilder<T> columnBuilder;

  /// Builds what is shown where a dragged card would go, as large as the card;
  /// null leaves the space empty.
  final WidgetBuilder? slotBuilder;

  /// Builds what goes along under the pointer as a card is moved, at most as large
  /// as the card, such as a small one with its name.
  ///
  /// Null shows the card itself. Outside the board, in a [RawDragArea], it is no
  /// wider than 240, so that a folder under it is seen.
  final Widget Function(BuildContext context, RawDrag<T> drag)? feedbackBuilder;

  /// Called when a card is put in a new place; null disables moving. For several
  /// cards it is called once for each, in order and before anything is drawn, so
  /// an app can undo them as one step. Each place is counted after the move before
  /// it.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows every place.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// Returns what tells cards apart, such as an id, different for each on the
  /// board; null uses the card itself.
  final Object Function(T item)? keyOf;

  /// Called with a card when it is clicked or tapped, or on Enter; null does
  /// nothing, and Enter then picks up the card.
  final ValueChanged<T>? onActivate;

  /// Returns what a screen reader can do with a card, such as the choices of its
  /// menu, beside the moves to another column; null for nothing more.
  final Map<CustomSemanticsAction, VoidCallback> Function(T item)? actionsOf;

  /// Whether a finger that rests on a card picks it up.
  ///
  /// Set it to false if a held card does something else first, such as open its
  /// menu. Then call [RawBoardItemDetails.pickUp] as the finger goes on, or no
  /// finger can move a card. A mouse and the keyboard move them as before.
  final bool touchDrags;

  /// Whether a dragged card is shown in the root overlay and not in the nearest
  /// one, such as over a menu that opens there. In a [RawDragArea] its own
  /// `useRootOverlay` counts.
  final bool useRootOverlay;

  /// The width of a column if the columns don't fit and the board scrolls sideways,
  /// at most 85 % of the board.
  /// If they fit, they fill the board, each up to 1.5 times this width.
  final double columnWidth;

  /// The space between two columns.
  final double columnSpacing;

  /// The space between two cards.
  final double itemSpacing;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The space round the cards of a column, which scrolls with them.
  final EdgeInsets itemsPadding;

  /// Scrolls the board sideways. You create it and dispose it; null creates
  /// one.
  final ScrollController? controller;

  /// The name for a screen reader; null for none.
  final String? semanticLabel;

  /// The steps in which cards and columns move, for a design on a grid; null
  /// moves them smoothly.
  final Size? moveStep;

  /// How the cards and the columns move to their place.
  final RawMotion motion;

  @override
  State<RawBoard<T>> createState() => _RawBoardState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [for (final c in columns) c.label]),
      )
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('itemBuilder', itemBuilder))
      ..add(ObjectFlagProperty.has('columnBuilder', columnBuilder))
      ..add(ObjectFlagProperty.has('slotBuilder', slotBuilder))
      ..add(ObjectFlagProperty.has('feedbackBuilder', feedbackBuilder))
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(ObjectFlagProperty.has('actionsOf', actionsOf))
      ..add(
        FlagProperty(
          'touchDrags',
          value: touchDrags,
          ifFalse: 'touchDrags: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'useRootOverlay',
          value: useRootOverlay,
          ifTrue: 'useRootOverlay: true',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 272))
      ..add(DoubleProperty('columnSpacing', columnSpacing, defaultValue: 12))
      ..add(DoubleProperty('itemSpacing', itemSpacing, defaultValue: 8))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'itemsPadding',
          itemsPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Size>('moveStep', moveStep, defaultValue: null))
      ..add(DiagnosticsProperty<RawMotion>('motion', motion));
  }
}

// A card that is picked up.
class _Held<T extends Object> extends DraggedThing implements NearSpot {
  _Held(
    this.board,
    this.item,
    this.key,
    this.origin, {
    required this.items,
    required this.themes,
    required super.byKeys,
  }) : from = origin,
       to = origin,
       keys = {
         key,
         for (final item in items)
           if (item is T) board._keyOf(item),
       };

  final _RawBoardState<T> board;
  final T item;
  final Object key;

  @override
  final List<Object> items;

  @override
  Object get taken => item;

  // The cards that go along, this one too.
  final Set<Object> keys;

  // Those of the board, where the page draws the card.
  final CapturedThemes? themes;

  // It is over another place of the page, outside the board.
  bool isOut = false;

  // It was let go of, and the app has moved it or not.
  bool isSettled = false;

  // Where it was picked up, and where the app's lists have it now.
  final RawBoardPlace origin;
  RawBoardPlace from;

  // Where it would go; null over a place that is refused.
  RawBoardPlace? to;

  // Where it was let go of.
  RawBoardPlace? asked;

  @override
  RawMotion get motion => board.widget.motion;

  @override
  RenderBox? get home => switch (to) {
    final to? => board._boxOf(to.column, key),
    null => null,
  };

  @override
  Widget build(BuildContext context, Animation<double> lift) {
    Widget card(BuildContext context) => board.widget.itemBuilder(
      context,
      item,
      RawBoardItemDetails(
        place: to ?? from,
        states: const {WidgetState.dragged},
        lift: lift,
      ),
    );
    final feedback = board.widget.feedbackBuilder, page = board._page;
    final shown = feedback != null
        ? HeldWhere(
            dragging: board._dragging,
            child: Builder(
              builder: (context) => feedback(
                context,
                RawDrag(taken: item, items: [...items.whereType<T>()]),
              ),
            ),
          )
        : page == null
        ? card(context)
        : HeldNarrower(
            held: this,
            page: page,
            isInside: () => board._hasSpot,
            isStepped: board.widget.moveStep != null,
            child: Builder(builder: card),
          );
    return themes?.wrap(shown) ?? shown;
  }

  @override
  DragSpot? spotNear(Offset at) => board._isNear(at) ? board : null;

  @override
  Offset stepped(Offset at, {Offset? home}) => board._stepped(at, home);

  @override
  void changed() => board._rebuild();

  @override
  void putBack() {
    board._page?.end(this);
    board._putBack(this);
  }

  @override
  void released() => board._page?.end(this);

  @override
  bool settle({required bool putBack}) => board._settle(this, putBack: putBack);

  @override
  void reveal() => board._revealHeld(this);
}

// A column as it is laid out: its scrolling, and the cards built in it.
class _Strip {
  _Strip({required bool keepsPlace})
    : reveal = RawRowReveal(keepsPlace: keepsPlace);

  final RawRowReveal reveal;
  final GlobalKey box = GlobalKey();
  final GlobalKey list = GlobalKey();
  final Map<Object, _BoardItemState> items = {};

  static RenderBox? boxOf(GlobalKey key) =>
      switch (key.currentContext?.findRenderObject()) {
        final RenderBox box when box.attached && box.hasSize => box,
        _ => null,
      };

  static Rect? rectOf(GlobalKey key) {
    final box = boxOf(key);
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }
}

// The place of a column in the board: open, on its way to that, or closing behind
// a column that is gone.
class _Slot {
  _Slot(this.id);

  final Object id;

  // How far it was open as the last change of the columns began, and how wide its
  // column was then; null for a new one, which has its last width from the start.
  double _from = 0;
  double? _widthFrom;

  // As laid out: where it begins, how wide its column is, and how much of that
  // shows.
  double start = 0, width = 0, shown = 0;

  // The column is gone. Its last picture, if it was drawn, stands in the place
  // until that is closed: nothing is built for it any more.
  bool isGone = false;
  final RawLastPicture picture = RawLastPicture();

  double openAt(double change) =>
      math.max(0, _from + ((isGone ? 0 : 1) - _from) * change);

  double widthAt(double change, double to) => switch (_widthFrom) {
    _ when isGone => width,
    final from? => from + (to - from) * change,
    null => to,
  };

  // Begins a change of the columns, the place [open] so far; null for a new one.
  void begin(double? open) {
    _from = open ?? 0;
    _widthFrom = open == null ? null : width;
  }

  // Open whole, in the width of all.
  void settle() {
    _from = 1;
    _widthFrom = null;
  }

  void leave(_RenderColumn? column) {
    isGone = true;
    picture.layer = column?.picture;
  }

  void comeBack() {
    isGone = false;
    picture.layer = null;
  }

  void dispose() => picture.layer = null;
}

class _RawBoardState<T extends Object> extends State<RawBoard<T>>
    with TickerProviderStateMixin
    implements DragSpot {
  final Map<Object, _Strip> _strips = {};
  // The columns' places in reading order, those that close too.
  List<_Slot> _slots = [];
  // From 0 to 1 as the places open and close after the columns changed.
  late final AnimationController _change = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(_columnsMoved);
  // The place that stays where it is on the screen meanwhile, and where it began.
  _Slot? _anchor;
  double _anchorFrom = 0;
  final Map<Object, FocusNode> _nodes = {};
  ScrollController? _ownController;

  // The card the board's tab stop is on.
  Object? _current;
  // What carries the cards: the page round the board, else its own.
  DragPage? _page;
  Dragging? _own;
  Dragging get _dragging =>
      _page?.dragging ??
      (_own ??= Dragging(this, vsync: this, targetAt: (_) => this));
  // Raised as the order of the cards changes: they glide to their new places.
  int _order = 0;

  // The width of a column and whether the board stops at them, as laid out.
  double _width = 0;
  bool _stops = false;

  ScrollController get _across =>
      widget.controller ??
      (_ownController ??= ScrollController(
        keepScrollOffset: keepsOwnPlace(context),
      ));

  RawWidgetsLocalizations get _words => RawWidgetsLocalizations.of(context);

  // The card that is picked up.
  _Held<T>? get _held => switch (_dragging.held) {
    final _Held<T> held when identical(held.board, this) => held,
    _ => null,
  };

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  _Strip _strip(Object column) => _strips.putIfAbsent(
    column,
    () => _Strip(keepsPlace: keepsOwnPlace(context)),
  );

  FocusNode _node(Object key) => _nodes.putIfAbsent(
    key,
    () =>
        FocusNode(debugLabel: 'RawBoard card')
          ..addListener(() => _focusChanged(key)),
  );

  RawBoardColumn<T>? _column(Object id) {
    for (final column in widget.columns) {
      if (column.id == id) return column;
    }
    return null;
  }

  // Where the app's lists have the card.
  RawBoardPlace? _placeOf(Object key) {
    for (final column in widget.columns) {
      final i = column.items.indexWhere((item) => _keyOf(item) == key);
      if (i >= 0) return RawBoardPlace(column.id, i);
    }
    return null;
  }

  // A column's cards as shown: a held one stands where it would go.
  List<T> _shown(RawBoardColumn<T> column) {
    final held = _held;
    if (held == null) return column.items;
    final shown = [
      for (final item in column.items)
        if (_keyOf(item) != held.key) item,
    ];
    if (held.to case final to? when to.column == column.id) {
      shown.insert(math.min(to.index, shown.length), held.item);
    }
    return shown;
  }

  @override
  void initState() {
    super.initState();
    _slots = [for (final column in widget.columns) _Slot(column.id)..settle()];
  }

  // Opens a place for each new column, and closes those of the columns that are
  // gone.
  void _arrange() {
    final ids = [for (final column in widget.columns) column.id];
    final here = {
      for (final slot in _slots)
        if (!slot.isGone) slot.id,
    };
    if (listEquals(ids, [
      for (final slot in _slots)
        if (!slot.isGone) slot.id,
    ])) {
      return;
    }
    final glides =
        // In another order they are there at once, and other columns altogether
        // are another board.
        !setEquals(ids.toSet(), here) &&
        ids.any(here.contains) &&
        _width > 0 &&
        widget.motion is! RawNoMotion &&
        RawMotionScope.of(context) == RawMotionMode.full &&
        TickerMode.valuesOf(context).enabled;
    final anchor = glides ? _looksAt() : null;
    final known = {for (final slot in _slots) slot.id: slot};
    final open = {
      for (final slot in _slots) slot.id: slot.openAt(_change.value),
    };
    // A place that closes stands behind the one it stood behind.
    final closing = <Object?, List<_Slot>>{};
    Object? last;
    for (final slot in _slots) {
      if (ids.contains(slot.id)) {
        last = slot.id;
        continue;
      }
      if (!glides) {
        slot.dispose();
        continue;
      }
      if (!slot.isGone) {
        slot.leave(switch (_strips[slot.id]?.box.currentContext
            ?.findRenderObject()) {
          final _RenderColumn column => column,
          _ => null,
        });
      }
      (closing[last] ??= []).add(slot);
    }
    final slots = <_Slot>[...?closing[null]];
    for (final id in ids) {
      final old = known[id];
      if (old != null && old.isGone) old.comeBack();
      slots
        ..add(old ?? _Slot(id))
        ..addAll(closing[id] ?? const []);
    }
    for (final slot in slots) {
      glides ? slot.begin(open[slot.id]) : slot.settle();
    }
    _slots = slots;
    _anchor = anchor;
    _anchorFrom = anchor?.start ?? 0;
    if (!glides) {
      _change.value = 1;
      return;
    }
    _change.value = 0;
    widget.motion.drive(_change, 1).whenComplete(() {
      if (mounted) setState(_settleColumns);
    });
  }

  // The column one looks at: the one with the focus, else the first that shows
  // whole. Null at the start of a wide board, where a new first column comes into
  // view.
  _Slot? _looksAt() {
    if (!_across.hasClients) return null;
    final position = _across.position;
    if (!position.hasPixels || !position.hasContentDimensions) return null;
    if (!_stops && position.pixels <= position.minScrollExtent + 0.5) {
      return null;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final from =
        position.pixels - (rtl ? widget.padding.right : widget.padding.left);
    final focused = _nodes.entries
        .where((entry) => entry.value.hasFocus)
        .map((entry) => entry.key)
        .firstOrNull;
    if (focused != null) {
      for (final slot in _slots) {
        if (_strips[slot.id]?.items.containsKey(focused) ?? false) {
          final sees =
              slot.start + slot.width > from &&
              slot.start < from + position.viewportDimension;
          if (sees) return slot;
        }
      }
    }
    final slack = _stops ? _width / 2 : 0.5;
    for (final slot in _slots) {
      if (slot.start >= from - slack) return slot;
    }
    return _slots.lastOrNull;
  }

  void _settleColumns() {
    for (final slot in _slots) {
      slot.isGone ? slot.dispose() : slot.settle();
    }
    _slots = [
      for (final slot in _slots)
        if (!slot.isGone) slot,
    ];
    // Where the board stops at each column, a hand may have let go of it between
    // two of them.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _change.isAnimating) return;
      final anchor = _anchor;
      _anchor = null;
      if (_across.hasClients && anchor != null && anchor.start != _anchorFrom) {
        // Moved as it was laid out, which saves no place to come back to.
        _across.position.didEndScroll();
      }
      if (!_stops || _dragging.follows || !_across.hasClients) return;
      if (_across.position.isScrollingNotifier.value) return;
      final step = _width + widget.columnSpacing;
      if (step > 0) _showColumn((_across.position.pixels / step).round());
    });
  }

  // The columns glide under a card that a pointer holds.
  void _columnsMoved() {
    if (_dragging.follows) _dragging.follow();
  }

  @override
  void didUpdateWidget(RawBoard<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _arrange();
    List<Object> keys(RawBoard<T> board) => [
      for (final column in board.columns) ...[
        column.id,
        for (final item in column.items) _keyOf(item),
      ],
    ];
    if (!listEquals(keys(oldWidget), keys(widget))) _order++;
    // What the app puts at a column's top is seen, however far down the column
    // was: a field alone would come into view without its label.
    for (final column in widget.columns) {
      if (column.top == null) continue;
      if (oldWidget.columns.any((c) => c.id == column.id && c.top == null)) {
        final cards = _strip(column.id).reveal.controller;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && cards.hasClients) cards.jumpTo(0);
        });
      }
    }
    final held = _held;
    if (held != null) {
      final place = _placeOf(held.key);
      if (place == null) {
        // The app took the card away. One that was put in another place of the
        // page says so first.
        if (!held.isOut || held.isSettled || !held.landing) _letGoOf(held);
      } else {
        held.from = place;
        if (held.landing) held.to = place;
        if (held.to case final to? when _column(to.column) == null) {
          held.to = place;
        }
      }
    }
  }

  bool _isHere = true;

  @override
  void deactivate() {
    _isHere = false;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _isHere = true;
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
    _change.dispose();
    for (final slot in _slots) {
      slot.dispose();
    }
    _ownController?.dispose();
    for (final strip in _strips.values) {
      strip.reveal.dispose();
    }
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  // Drops what stands for columns and cards that are gone, once their widgets
  // are.
  void _forget() {
    final keys = {
      for (final column in widget.columns)
        for (final item in column.items) _keyOf(item),
    };
    final ids = {for (final column in widget.columns) column.id};
    final nodes = [
      for (final MapEntry(:key, :value) in _nodes.entries)
        if (!keys.contains(key)) (key, value),
    ];
    final strips = [
      for (final MapEntry(:key, :value) in _strips.entries)
        if (!ids.contains(key)) (key, value),
    ];
    if (nodes.isEmpty && strips.isEmpty) return;
    for (final (key, _) in nodes) {
      _nodes.remove(key);
    }
    for (final (key, _) in strips) {
      _strips.remove(key);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final (_, node) in nodes) {
        node.dispose();
      }
      for (final (_, strip) in strips) {
        strip.reveal.dispose();
      }
    });
  }

  // "To do, 2 of 5": where [place] is, of the cards shown with one there.
  String _where(RawBoardPlace place) {
    final column = _column(place.column);
    if (column == null) return '';
    final words = _words, held = _held;
    final count = held != null && held.to?.column != column.id
        ? _others(column, held) + 1
        : _shown(column).length;
    return [
      column.label,
      words.positionLabel(place.index + 1, count),
    ].join(words.listSeparator);
  }

  // The cards in [column] without the held one.
  int _others(RawBoardColumn<T> column, _Held<T> held) =>
      column.items.where((item) => _keyOf(item) != held.key).length;

  bool _allows(_Held<T> held, RawBoardPlace to) =>
      _movesTo(held, to).every((move) => widget.canMove?.call(move) ?? true);

  // The moves that bring the held card to [to], and those that go along behind
  // it. Each is counted after the one before.
  List<RawBoardMove<T>> _movesTo(_Held<T> held, RawBoardPlace to) {
    if (to == held.from) return const [];
    if (held.keys.length == 1) {
      return [RawBoardMove(item: held.item, from: held.from, to: to)];
    }
    final lists = {
      for (final column in widget.columns) column.id: [...column.items],
    };
    final into = lists[to.column]!;
    // The first card behind the place that stays.
    final behind = into
        .map(_keyOf)
        .where((key) => key != held.key)
        .skip(to.index)
        .where((key) => !held.keys.contains(key))
        .firstOrNull;
    final moves = <RawBoardMove<T>>[];
    for (final column in widget.columns) {
      for (final item in column.items) {
        final key = _keyOf(item);
        if (!held.keys.contains(key)) continue;
        bool isIt(T other) => _keyOf(other) == key;
        final list = lists[column.id]!, from = list.indexWhere(isIt);
        list.removeAt(from);
        final at = behind == null
            ? into.length
            : into.indexWhere((other) => _keyOf(other) == behind);
        into.insert(at, item);
        final move = RawBoardMove(
          item: item,
          from: RawBoardPlace(column.id, from),
          to: RawBoardPlace(to.column, at),
        );
        if (move.from != move.to) moves.add(move);
      }
    }
    return moves;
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

  // -- In a page with other places --------------------------------------

  // A card in hand, with what goes along: all that is selected, if it is.
  _Held<T> _take(
    T item,
    Object key,
    RawBoardPlace from, {
    required bool byKeys,
  }) {
    final page = _page, selected = page?.selected ?? const <Object>[];
    final isSelected = selected.any(
      (other) => other is T && _keyOf(other) == key,
    );
    return _Held(
      this,
      item,
      key,
      from,
      items: List.unmodifiable(isSelected ? selected : [item]),
      themes: page == null
          ? null
          : InheritedTheme.capture(from: context, to: page.state.context),
      byKeys: byKeys,
    );
  }

  // Whether the held card is over the board, or a place in the board itself: that
  // would move away from under the pointer if the cards closed up.
  bool get _hasSpot => switch (_page?.spot) {
    final spot? when identical(spot, this) => true,
    DragSpot(:final context) when context.mounted => identical(
      context.findAncestorStateOfType<_RawBoardState<T>>(),
      this,
    ),
    _ => false,
  };

  // Whether the board is meant at [at], where nothing else is: a little beside it
  // too, as at its edges it scrolls.
  bool _isNear(Offset at) {
    final board = mounted ? context.findRenderObject() : null;
    return board is RenderBox &&
        board.hasSize &&
        (Offset.zero & board.size)
            .inflate(_boardEdge)
            .contains(board.globalToLocal(at));
  }

  // The app took the held card away.
  void _letGoOf(_Held<T> held) {
    final page = _page;
    if (page == null) return _dragging.letGo();
    // The others in the page may be built already.
    held.to = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!page.state.mounted || !identical(page.dragging.held, held)) return;
      page.dragging.letGo();
      held.changed();
    });
  }

  @override
  bool takes(DraggedThing thing) =>
      thing is _Held<T> &&
      identical(thing.board, this) &&
      widget.onMove != null;

  // The keyboard brings it back: to where it was taken.
  @override
  void enter(DraggedThing thing, DragStep step) => setState(() {
    final held = thing as _Held<T>;
    held
      ..isOut = false
      ..to = held.from;
  });

  @override
  void leave(DraggedThing thing) {
    final held = _held;
    if (!mounted || held == null || !identical(held, thing) || held.landing) {
      return;
    }
    setState(() {
      held.isOut = true;
      if (held.byKeys) {
        // It stays, as that is where the keys go.
        held.to = held.from;
      } else if (!_hasSpot) {
        // The cards close up behind it.
        held.to = null;
      }
      _order++;
    });
  }

  @override
  bool step(DraggedThing thing, DragStep step) {
    final held = thing as _Held<T>, to = _stepFrom(held, step);
    if (to == null) return false;
    _carryTo(held, to);
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) {
    final held = thing as _Held<T>;
    final to = enters ? held.from : _stepFrom(held, step);
    return to == null ? null : _where(to);
  }

  RawBoardPlace? _stepFrom(_Held<T> held, DragStep step) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return switch (step) {
      DragStep.down => _beside(held, 1, 0),
      DragStep.up => _beside(held, -1, 0),
      DragStep.right => _beside(held, 0, rtl ? -1 : 1),
      DragStep.left => _beside(held, 0, rtl ? 1 : -1),
      // In reading order: down a column, and on at the top of the next.
      DragStep.next => _beside(held, 1, 0) ?? _beside(held, 0, 1, atEnd: false),
      DragStep.last =>
        _beside(held, -1, 0) ?? _beside(held, 0, -1, atEnd: true),
    };
  }

  @override
  String get placeLabel => switch (_held?.to) {
    final to? => _where(to),
    null => '',
  };

  @override
  Rect? get placeRect => switch (_held) {
    final held? => rectInView(_boxOf((held.to ?? held.from).column, held.key)),
    null => null,
  };

  // The board did so as the card went there.
  @override
  void reveal() {}

  @override
  bool? get hasScrolled => _hasScrolled;
  bool _hasScrolled = false;

  RenderBox? _boxOf(Object column, Object key) =>
      switch (_strip(column).items[key]?.context.findRenderObject()) {
        final RenderBox box when box.attached && box.hasSize => box,
        _ => null,
      };

  // A pointer.

  void _pointerDown(T item, PointerDownEvent event) {
    if (event.buttons != kPrimaryButton) return;
    final key = _keyOf(item);
    if (_current != key) setState(() => _current = key);
    if (widget.onMove == null || _dragging.held != null) return;
    _dragging.pointerDown(
      event,
      key: key,
      rest: widget.touchDrags ? _rest : null,
      take: (position) => _pickUpAt(key, position),
    );
  }

  Drag? _pickUpAt(Object key, Offset position) {
    final from = _placeOf(key);
    final column = from == null ? null : _column(from.column);
    final box = column == null ? null : _boxOf(column.id, key);
    if (!mounted || _dragging.held != null || from == null || box == null) {
      return null;
    }
    final page = _page;
    final held = _take(column!.items[from.index], key, from, byKeys: false)
      ..size = Size(box.size.width, box.size.height);
    final corner = box.localToGlobal(Offset.zero);
    return page == null
        ? _dragging.takeAt(held, corner: corner, pointer: position)
        : page.takeAt(held, corner: corner, pointer: position);
  }

  bool _scrolled(ScrollUpdateNotification notification) {
    if (_dragging.follows) _dragging.follow();
    return false;
  }

  // The column and the board scroll near their edges, and the place opens under
  // the card.
  @override
  void aim(DraggedThing thing, double seconds) {
    final held = _held;
    if (!identical(held, thing)) return;
    held!.isOut = false;
    _hasScrolled = false;
    final at = thing.pointer;
    RawBoardColumn<T>? nearest;
    var least = double.infinity;
    final opening = {
      for (final slot in _slots)
        if (slot.shown < slot.width) slot.id,
    };
    for (final column in widget.columns) {
      if (opening.contains(column.id)) continue;
      final rect = _Strip.rectOf(_strip(column.id).box);
      if (rect == null) continue;
      final away = at.dx < rect.left
          ? rect.left - at.dx
          : math.max(0.0, at.dx - rect.right);
      if (away < least) {
        least = away;
        nearest = column;
      }
    }
    if (nearest == null) return;
    final strip = _strip(nearest.id);
    final list = _Strip.rectOf(strip.list);
    if (list != null) {
      _scrollOn(
        strip.reveal.controller,
        pastEdge(at.dy, list.top, list.bottom, _columnEdge) *
            _columnSpeed *
            seconds,
      );
    }
    final board = context.findRenderObject();
    if (board is RenderBox && board.hasSize) {
      final left = board.localToGlobal(Offset.zero).dx;
      final by =
          pastEdge(at.dx, left, left + board.size.width, _boardEdge) *
          _boardSpeed *
          seconds;
      final rtl = Directionality.of(context) == TextDirection.rtl;
      _scrollOn(_across, rtl ? -by : by);
    }
    _aim(held, nearest, strip);
  }

  void _scrollOn(ScrollController list, double by) {
    final before = list.hasClients ? list.position.pixels : 0.0;
    scrollOn(list, by);
    if (list.hasClients && list.position.pixels != before) _hasScrolled = true;
  }

  // The place is before the first card whose middle lies below the held one's.
  void _aim(_Held<T> held, RawBoardColumn<T> column, _Strip strip) {
    final middle = _dragging.corner.dy + held.size.height / 2;
    final cards = [
      for (final item in _shown(column))
        if (_keyOf(item) != held.key) _keyOf(item),
    ];
    var index = 0;
    for (var i = 0; i < cards.length; i++) {
      final box = strip.items[cards[i]]?.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final height = box.size.height;
      if (box.localToGlobal(Offset(0, height / 2)).dy > middle) {
        index = i;
        break;
      }
      index = i + 1;
    }
    final place = RawBoardPlace(column.id, index);
    final to = _allows(held, place) ? place : null;
    if (to == held.to) return;
    RawHaptics.of(context).selectionChanged?.call();
    setState(() {
      held.to = to;
      _order++;
    });
  }

  @override
  bool put(DraggedThing thing) {
    final held = _held;
    final to = held?.to;
    if (!identical(held, thing) || held == null || to == null) return false;
    held.asked = to;
    final moves = _movesTo(held, to), onMove = widget.onMove;
    if (onMove != null) moves.forEach(onMove);
    if (moves.isEmpty) _order++;
    _rebuild();
    return true;
  }

  void _putBack(_Held<T> held) => setState(() {
    held.asked = held.to = held.from;
    _order++;
  });

  // Once the app has built with a move or let it be: says where the card is.
  bool _settle(_Held<T> held, {required bool putBack}) {
    held.isSettled = true;
    final place = _placeOf(held.key), there = _page?.placedAt;
    final isElsewhere = held.isOut && !putBack && there != null;
    if (isElsewhere) {
      final words = _words;
      _dragging.say([words.boardPutDownLabel, there].join(words.listSeparator));
    }
    if (place == null) {
      if (isElsewhere && held.byKeys) _focusNear(held.from);
      return false;
    }
    if (place != held.to) {
      setState(() {
        held.to = place;
        _order++;
      });
    }
    if (isElsewhere) return true;
    final words = _words;
    _dragging.say(
      putBack || place == held.origin && held.asked != held.origin
          ? words.boardPutBackLabel
          : [words.boardPutDownLabel, _where(place)].join(words.listSeparator),
    );
    return true;
  }

  // The card went with the focus: on to the one that stands there now.
  void _focusNear(RawBoardPlace place) {
    final column = switch (_column(place.column)) {
      final column? when column.items.isNotEmpty => column,
      _ => widget.columns.where((c) => c.items.isNotEmpty).firstOrNull,
    };
    if (column == null) return;
    final next = column.items[math.min(place.index, column.items.length - 1)];
    setState(() => _current = _keyOf(next));
    _node(_keyOf(next)).requestFocus();
  }

  void _revealHeld(_Held<T> held) {
    if (held.byKeys) {
      if (_placeOf(held.key) case final place?) _reveal(place);
      return;
    }
    // On a phone the board stops at the column the card went to.
    final column = widget.columns.indexWhere((c) => c.id == held.to?.column);
    if (_stops && column >= 0) _showColumn(column);
  }

  // Where a card at [at] is drawn: there, or at the nearest of its steps. They
  // are counted from the board's corner, and on its way home from there, so that
  // the last one is its place.
  Offset _stepped(Offset at, Offset? home) {
    final step = widget.moveStep;
    // A page still draws the card in the frame in which its board goes away.
    if (step == null || step.isEmpty || !_isHere) return at;
    final board = context.findRenderObject();
    if (board is! RenderBox) return at;
    final from = home ?? board.localToGlobal(Offset.zero);
    final way = at - from;
    return from +
        Offset(
          (way.dx / step.width).roundToDouble() * step.width,
          (way.dy / step.height).roundToDouble() * step.height,
        );
  }

  // The offset the board shows column [index] whole at, moving least.
  void _showColumn(int index) {
    if (!_across.hasClients || _width == 0) return;
    final position = _across.position;
    final start = index * (_width + widget.columnSpacing);
    final end =
        start + _width + widget.padding.horizontal - position.viewportDimension;
    final to = _stops
        ? start
        : position.pixels.clamp(math.min(start, end), math.max(start, end));
    _glideTo(
      position,
      to.clamp(position.minScrollExtent, position.maxScrollExtent).toDouble(),
    );
  }

  void _glideTo(ScrollPosition position, double to) {
    if (to == position.pixels) return;
    if (RawMotionScope.of(context) != RawMotionMode.full) {
      position.jumpTo(to);
    } else {
      position
          .animateTo(
            to,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
          )
          .ignore();
    }
  }

  // The keyboard.

  void _focusChanged(Object key) {
    final node = _nodes[key];
    if (!mounted || node == null) return;
    if (node.hasFocus) {
      if (_current != key) setState(() => _current = key);
      return;
    }
    // The focus left a card that is picked up: it is put down. Not while the
    // card itself changes its column.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final held = _held;
      if (mounted &&
          held != null &&
          held.byKeys &&
          held.key == key &&
          !node.hasFocus) {
        _dragging.put(held, commit: true);
      }
    });
  }

  KeyEventResult _onKey(T item, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final key = _keyOf(item);
    // Not a key for something in the card.
    if (!_node(key).hasPrimaryFocus) return KeyEventResult.ignored;
    final held = _held;
    final holds = held != null && held.byKeys && held.key == key;
    if (_dragging.held != null && !holds) return KeyEventResult.ignored;
    final pressed = event.logicalKey;
    final enter =
        pressed == LogicalKeyboardKey.enter ||
        pressed == LogicalKeyboardKey.numpadEnter;
    if (pressed == LogicalKeyboardKey.space ||
        enter && (holds || widget.onActivate == null)) {
      if (widget.onMove == null) return KeyEventResult.ignored;
      // A key held down does not pick it up and put it down again.
      if (event is KeyDownEvent) {
        holds ? _dragging.put(held, commit: true) : _pickUp(item, key);
      }
      return KeyEventResult.handled;
    }
    if (pressed == LogicalKeyboardKey.escape && holds) {
      _dragging.put(held, commit: false);
      return KeyEventResult.handled;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (down, on) = switch (pressed) {
      LogicalKeyboardKey.arrowDown => (1, 0),
      LogicalKeyboardKey.arrowUp => (-1, 0),
      LogicalKeyboardKey.arrowRight => (0, rtl ? -1 : 1),
      LogicalKeyboardKey.arrowLeft => (0, rtl ? 1 : -1),
      _ => (0, 0),
    };
    if (down == 0 && on == 0) return KeyEventResult.ignored;
    if (!holds) {
      _go(key, down, on);
    } else if (_page case final page?) {
      return page.key(held, event);
    } else if (_beside(held, down, on) case final to?) {
      _carryTo(held, to);
      _dragging.say(_where(to));
    }
    return KeyEventResult.handled;
  }

  // The focus to the next card, or to the column beside with cards in it.
  void _go(Object key, int down, int on) {
    final from = _placeOf(key);
    if (from == null) return;
    var column = widget.columns.indexWhere((c) => c.id == from.column);
    var index = from.index + down;
    if (on != 0) {
      do {
        column += on;
        if (column < 0 || column >= widget.columns.length) return;
      } while (widget.columns[column].items.isEmpty);
      index = math.min(index, widget.columns[column].items.length - 1);
    }
    final items = widget.columns[column].items;
    if (index < 0 || index >= items.length) return;
    final next = _keyOf(items[index]);
    setState(() => _current = next);
    _node(next).requestFocus();
    _reveal(RawBoardPlace(widget.columns[column].id, index));
  }

  void _reveal(RawBoardPlace place) {
    final column = widget.columns.indexWhere((c) => c.id == place.column);
    if (column < 0) return;
    final row = widget.columns[column].top == null ? 0 : 1;
    _strip(place.column).reveal.reveal(place.index + row);
    _showColumn(column);
  }

  void _pickUp(T item, Object key) {
    final from = _placeOf(key);
    if (from == null) return;
    final held = _take(item, key, from, byKeys: true);
    if (_page case final page?) {
      page.take(held, label: widget.labelOf(item), at: this);
      return;
    }
    _dragging.take(held);
    final words = _words;
    _dragging.say(
      [
        words.boardPickedUpLabel,
        widget.labelOf(item),
        _where(from),
      ].join(words.listSeparator),
    );
  }

  // The next allowed place for a card that the keyboard holds, [down] in its
  // column or [on] to another one: beside it, or with [atEnd] at an end of it.
  RawBoardPlace? _beside(_Held<T> held, int down, int on, {bool? atEnd}) {
    final at = held.to!;
    var column = widget.columns.indexWhere((c) => c.id == at.column);
    var to = at;
    do {
      column += on;
      if (column < 0 || column >= widget.columns.length) return null;
      final others = _others(widget.columns[column], held);
      final index = switch (atEnd) {
        null => at.index + down,
        true => others,
        false => 0,
      };
      if (index < 0 || on == 0 && index > others) return null;
      to = RawBoardPlace(widget.columns[column].id, math.min(index, others));
      // Past a column that refuses it, to the next that does not.
    } while (on != 0 && !_allows(held, to));
    return _allows(held, to) ? to : null;
  }

  void _carryTo(_Held<T> held, RawBoardPlace to) {
    setState(() {
      held.to = to;
      _order++;
    });
    _reveal(to);
  }

  // A screen reader's: to the top of another column, and the app's own.
  Map<CustomSemanticsAction, VoidCallback>? _actions(T item) {
    final own = widget.actionsOf?.call(item);
    final onMove = widget.onMove;
    if (onMove == null) return own;
    final key = _keyOf(item);
    final from = _placeOf(key);
    if (from == null) return own;
    final words = _words, page = _page;
    return {
      if (page != null && page.dragging.held == null)
        CustomSemanticsAction(label: words.boardPickUpLabel): () {
          _node(key).requestFocus();
          _pickUp(item, key);
        },
      for (final column in widget.columns)
        if (column.id != from.column)
          if (RawBoardMove(
                item: item,
                from: from,
                to: RawBoardPlace(column.id, 0),
              )
              case final move when widget.canMove?.call(move) ?? true)
            CustomSemanticsAction(
              label: words.boardMoveToLabel(column.label),
            ): () {
              if (_dragging.held != null) return;
              onMove(move);
              WidgetsBinding.instance
                ..addPostFrameCallback((_) {
                  if (!mounted) return;
                  final place = _placeOf(key);
                  if (place != null && place != from) {
                    _reveal(place);
                    _dragging.say(
                      [
                        widget.labelOf(item),
                        _where(place),
                      ].join(words.listSeparator),
                    );
                  }
                })
                ..ensureVisualUpdate();
            },
      ...?own,
    };
  }

  Widget _card(BuildContext context, RawBoardColumn<T> column, T item, int i) {
    final key = _keyOf(item);
    final held = _held;
    final isHeld = held != null && held.key == key;
    final lifted = switch (_dragging.lifted) {
      final _Held<T> lifted => lifted.key,
      _ => null,
    };
    // Under a pointer: its place stands empty, or as the design system has it.
    final isSlot = isHeld && !held.byKeys;
    final place = RawBoardPlace(column.id, i);
    final stop = key == _current;
    final node = _node(key);
    final slot = widget.slotBuilder, page = _page;
    final holdsByKeys = page != null && isHeld && held.byKeys && !held.landing;
    final actions = _actions(item);
    final card = FocusTraversalGroup(
      policy: _CardOrder(
        node,
        isStop: stop,
        requestFocusCallback: _requestFocus,
      ),
      child: RawButton(
        focusNode: node,
        enabled: true,
        onPressed: holdsByKeys
            ? () => page.dragging.put(held, commit: true)
            : widget.onActivate == null
            ? null
            : () => widget.onActivate!(item),
        role: widget.onActivate == null && !holdsByKeys
            ? RawButtonRole.none
            : RawButtonRole.button,
        mergeSemantics: false,
        mouseCursor: widget.onMove != null && widget.onActivate == null
            ? SystemMouseCursors.grab
            : null,
        // While the keyboard holds it in a page, the place is the value.
        semanticValue: holdsByKeys
            ? null
            : _words.positionLabel(i + 1, _shown(column).length),
        semanticHint: widget.onMove == null
            ? null
            : _words.boardItemHint(_words.keyboardKeySpace),
        onKeyEvent: (_, event) => _onKey(item, event),
        // The actions inside the button, so that they are the card's own node's.
        builder: (context, states, _) => _said(
          holdsByKeys ? page : null,
          actions,
          widget.itemBuilder(
            context,
            item,
            RawBoardItemDetails(
              place: place,
              states: {
                ...states.difference(const {WidgetState.disabled}),
                if (held?.keys.contains(key) ?? false) WidgetState.dragged,
              },
              lift: key == lifted && !isSlot
                  ? _dragging.lift
                  : kAlwaysDismissedAnimation,
              pickUp: widget.onMove == null
                  ? null
                  : () => _dragging.pickUp(key),
            ),
          ),
        ),
      ),
    );
    return _BoardItem(
      key: ValueKey<Object>(key),
      strip: _strip(column.id),
      itemKey: key,
      order: _order,
      // Not a slot, which opens where the card is.
      motion: isSlot ? null : widget.motion,
      step: widget.moveStep?.height,
      child: Listener(
        onPointerDown: (event) => _pointerDown(item, event),
        // The same tree with the card and without: what is in it keeps its
        // state while it is in the hand.
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (isSlot && slot != null) Positioned.fill(child: slot(context)),
            Visibility.maintain(
              key: const ValueKey('card'),
              visible: !isSlot,
              child: card,
            ),
          ],
        ),
      ),
    );
  }

  Widget _said(
    DragPage? page,
    Map<CustomSemanticsAction, VoidCallback>? actions,
    Widget card,
  ) => _page == null
      ? Semantics(customSemanticsActions: actions, child: card)
      : HeldSemantics(page: page, actions: actions ?? const {}, child: card);

  Widget _cards(BuildContext context, RawBoardColumn<T> column) {
    final strip = _strip(column.id);
    final shown = _shown(column);
    final top = column.top;
    final before = top == null ? 0 : 1;
    final last = shown.length + before - 1;
    final rows = {
      for (final (i, item) in shown.indexed) ValueKey<Object>(_keyOf(item)): i,
    };
    return KeyedSubtree(
      key: strip.list,
      child: ListView.builder(
        // Under the board's own key each column has a place of its own.
        key: strip.reveal.controller.keepScrollOffset
            ? PageStorageKey<Object>(column.id)
            : null,
        controller: strip.reveal.controller,
        padding: widget.itemsPadding,
        itemCount: shown.length + before,
        // The cards are layers of their own, inside what moves them.
        addRepaintBoundaries: false,
        findChildIndexCallback: (key) => switch (rows[key]) {
          final i? => i + before,
          null => null,
        },
        itemBuilder: (context, index) {
          final child = index < before
              ? top!
              : _card(context, column, shown[index - before], index - before);
          return Padding(
            key: index < before ? null : child.key,
            padding: EdgeInsets.only(
              bottom: index == last ? 0 : widget.itemSpacing,
            ),
            child: strip.reveal.row(index, child),
          );
        },
      ),
    );
  }

  // How the app brings what Tab reaches into view.
  TraversalRequestFocusCallback? get _requestFocus =>
      FocusTraversalGroup.maybeOf(context)?.requestFocusCallback;

  @override
  Widget build(BuildContext context) {
    _forget();
    if (_current == null || _placeOf(_current!) == null) {
      _current = null;
      for (final column in widget.columns) {
        if (column.items.isEmpty) continue;
        _current = _keyOf(column.items.first);
        break;
      }
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: _page != null
          ? MetaData(
              metaData: this,
              behavior: HitTestBehavior.translucent,
              child: LayoutBuilder(builder: _columns),
            )
          : DragLayer(
              dragging: _dragging,
              useRootOverlay: widget.useRootOverlay,
              child: LayoutBuilder(builder: _columns),
            ),
    );
  }

  Widget _columns(BuildContext context, BoxConstraints constraints) {
    assert(() {
      if (constraints.hasBoundedHeight && constraints.hasBoundedWidth) {
        return true;
      }
      throw FlutterError.fromParts([
        ErrorSummary(
          'A board was given unbounded ${constraints.hasBoundedHeight ? 'width' : 'height'}.',
        ),
        ErrorDescription(
          'Its columns scroll on their own, so it has to know how large it is.',
        ),
        ErrorHint('Put it in an Expanded or in a SizedBox with a height.'),
      ]);
    }());
    final columns = widget.columns;
    final room = constraints.maxWidth - widget.padding.horizontal;
    final share = columns.isEmpty
        ? room
        : (room - widget.columnSpacing * (columns.length - 1)) / columns.length;
    _width = share >= widget.columnWidth
        ? math.min(share, widget.columnWidth * 1.5)
        : math.min(widget.columnWidth, room * 0.85);
    // Less than two columns wide: it stops at each.
    _stops =
        share < widget.columnWidth && room < _width * 2 + widget.columnSpacing;
    final held = _held;
    final board = SingleChildScrollView(
      controller: _across,
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      physics: _stops
          ? _ColumnPhysics(
              step: () => _width + widget.columnSpacing,
              // While a card moves it on, or columns come and go, it stops
              // nowhere.
              rests: () => !_dragging.follows && !_change.isAnimating,
            )
          : null,
      child: SizedBox(
        height: constraints.maxHeight - widget.padding.vertical,
        child: _Columns(
          slots: _slots,
          change: _change,
          width: math.max(0, _width),
          spacing: widget.columnSpacing,
          step: widget.moveStep?.width,
          controller: _across,
          anchor: _anchor,
          children: [
            for (final (i, column) in columns.indexed)
              _Column(
                key: _strip(column.id).box,
                // Tab goes through one column, then the next.
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: _requestFocus,
                  ),
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    label: column.label,
                    child: widget.columnBuilder(
                      context,
                      RawBoardColumnDetails(
                        column: column,
                        index: i,
                        count: _shown(column).length,
                        isTarget:
                            held != null &&
                            !held.landing &&
                            !held.isOut &&
                            held.to?.column == column.id,
                      ),
                      _cards(context, column),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: _scrolled,
      child: board,
    );
  }
}

// A column. What was last drawn of it can be shown on after it is gone.
class _Column extends SingleChildRenderObjectWidget {
  const _Column({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderColumn();
}

class _RenderColumn extends RenderProxyBox implements RawPaintsNothing {
  @override
  bool get isRepaintBoundary => true;

  OffsetLayer? get picture => layer as OffsetLayer?;
}

// The columns beside each other, each in its place of [slots]. The places open and
// close with [change] as this is laid out: no column is built again for it.
class _Columns extends MultiChildRenderObjectWidget {
  const _Columns({
    required this.slots,
    required this.change,
    required this.width,
    required this.spacing,
    required this.step,
    required this.controller,
    required this.anchor,
    required super.children,
  });

  final List<_Slot> slots;
  final AnimationController change;
  final double width;
  final double spacing;
  final double? step;
  final ScrollController controller;
  final _Slot? anchor;

  @override
  _RenderColumns createRenderObject(BuildContext context) =>
      _RenderColumns(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderColumns renderObject) =>
      renderObject.update(this, Directionality.of(context));
}

class _ColumnParentData extends ContainerBoxParentData<RenderBox> {
  _Slot? slot;
}

class _RenderColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnParentData>
    implements RawPaintsNothing {
  _RenderColumns(this._widget, this._direction);

  _Columns _widget;
  TextDirection _direction;

  void update(_Columns widget, TextDirection direction) {
    final last = _widget;
    _widget = widget;
    if (!identical(last.slots, widget.slots) ||
        last.width != widget.width ||
        last.spacing != widget.spacing ||
        last.step != widget.step ||
        direction != _direction) {
      _direction = direction;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnParentData) {
      child.parentData = _ColumnParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widget.change.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _widget.change.removeListener(markNeedsLayout);
    super.detach();
  }

  // In whole steps while it moves, where the design is on a grid.
  double _stepped(double value) => switch (_widget.step) {
    final step? when step > 0 && _widget.change.isAnimating =>
      (value / step).roundToDouble() * step,
    _ => value,
  };

  @override
  void performLayout() {
    final change = _widget.change.value;
    final height = constraints.maxHeight;
    final anchor = _widget.anchor;
    final stood = anchor?.start;
    var child = firstChild;
    var start = 0.0;
    for (final slot in _widget.slots) {
      final width = slot.width = math.max(
        0,
        _stepped(slot.widthAt(change, _widget.width)),
      );
      final open = slot.openAt(change);
      slot
        ..start = _stepped(start)
        ..shown = math.min(width, _stepped(open * width));
      start += open * (width + _widget.spacing);
      if (slot.isGone) continue;
      final data = child!.parentData! as _ColumnParentData..slot = slot;
      child.layout(BoxConstraints.tightFor(width: width, height: height));
      child = data.nextSibling;
    }
    final end = _widget.slots.isEmpty
        ? 0.0
        : math.max(0.0, _stepped(start - _widget.spacing));
    size = constraints.constrain(Size(end, height));
    child = firstChild;
    while (child != null) {
      final data = child.parentData! as _ColumnParentData;
      data.offset = Offset(_leftOf(data.slot!), 0);
      child = data.nextSibling;
    }
    // Before the view asks how far it can scroll, so that nothing is drawn a frame
    // late.
    if (anchor != null && stood != null && stood != anchor.start) {
      final controller = _widget.controller;
      if (controller.positions.length == 1 && controller.position.hasPixels) {
        controller.position.correctBy(anchor.start - stood);
      }
    }
  }

  double _leftOf(_Slot slot) => switch (_direction) {
    TextDirection.ltr => slot.start,
    TextDirection.rtl => size.width - slot.start - slot.width,
  };

  // What shows of a place that is not open whole. What a column draws over and
  // under itself, such as its shadow, is not cut off.
  Rect? _windowOf(_Slot slot) => slot.shown >= slot.width
      ? null
      : Rect.fromLTWH(
          _direction == TextDirection.ltr
              ? slot.start
              : size.width - slot.start - slot.shown,
          -size.height,
          slot.shown,
          size.height * 3,
        );

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = firstChild;
    for (final slot in _widget.slots) {
      final box = slot.isGone ? null : child;
      if (box != null) {
        child = (box.parentData! as _ColumnParentData).nextSibling;
      }
      if (slot.shown <= 0) continue;
      final at = Offset(_leftOf(slot), 0);
      void draw(PaintingContext context, Offset offset) {
        if (box != null) {
          context.paintChild(box, offset + at);
        } else if (slot.picture.layer case final picture?) {
          picture.offset = offset + at;
          context.addLayer(picture);
        }
      }

      if (_windowOf(slot) case final window?) {
        context.pushClipRect(needsCompositing, offset, window, draw);
      } else {
        draw(context, offset);
      }
    }
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      switch (child.parentData) {
        _ColumnParentData(:final slot?) => _windowOf(slot),
        _ => null,
      };

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final box = child;
      final data = box.parentData! as _ColumnParentData;
      final window = data.slot == null ? null : _windowOf(data.slot!);
      if (window == null || window.contains(position)) {
        final hit = result.addWithPaintOffset(
          offset: data.offset,
          position: position,
          hitTest: (result, at) => box.hitTest(result, position: at),
        );
        if (hit) return true;
      }
      child = data.previousSibling;
    }
    return false;
  }
}

// Tab goes to a card first, then through what is in it, wherever that stands,
// and into no card but the board's stop. (Not by
// `Focus.descendantsAreTraversable`: a button built anew under a false one is
// left out for good.)
class _CardOrder extends ReadingOrderTraversalPolicy {
  _CardOrder(this.card, {required this.isStop, super.requestFocusCallback});

  final FocusNode card;
  final bool isStop;

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    if (!isStop) {
      return descendants.where(
        (node) => node == currentNode || currentNode.ancestors.contains(node),
      );
    }
    final sorted = super.sortDescendants(descendants, currentNode).toList();
    return sorted.remove(card) ? [card, ...sorted] : sorted;
  }
}

// One card in its column: known to the column by its key, and gliding to its
// new place as the order changes.
class _BoardItem extends StatefulWidget {
  const _BoardItem({
    super.key,
    required this.strip,
    required this.itemKey,
    required this.order,
    required this.motion,
    required this.step,
    required this.child,
  });

  final _Strip strip;
  final Object itemKey;
  final int order;
  final RawMotion? motion;
  final double? step;
  final Widget child;

  @override
  State<_BoardItem> createState() => _BoardItemState();
}

class _BoardItemState extends State<_BoardItem>
    with SingleTickerProviderStateMixin {
  // How far the card is still from its place.
  late final AnimationController _away = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    widget.strip.items[widget.itemKey] = this;
  }

  @override
  void didUpdateWidget(_BoardItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.strip, widget.strip) ||
        oldWidget.itemKey != widget.itemKey) {
      _leave(oldWidget);
      widget.strip.items[widget.itemKey] = this;
    }
  }

  @override
  void dispose() {
    _leave(widget);
    _away.dispose();
    super.dispose();
  }

  void _leave(_BoardItem widget) {
    if (identical(widget.strip.items[widget.itemKey], this)) {
      widget.strip.items.remove(widget.itemKey);
    }
  }

  void _glideFrom(double away) {
    final motion = widget.motion;
    if (!mounted || motion == null) return;
    _away.value = away;
    motion.drive(_away, 0, mode: RawMotionScope.of(context));
  }

  @override
  Widget build(BuildContext context) => _Glide(
    away: _away,
    step: widget.step,
    order: widget.order,
    glides:
        widget.motion != null &&
        RawMotionScope.of(context) == RawMotionMode.full,
    onMoved: _glideFrom,
    child: RepaintBoundary(child: widget.child),
  );
}

class _Glide extends SingleChildRenderObjectWidget {
  const _Glide({
    required this.away,
    required this.step,
    required this.order,
    required this.glides,
    required this.onMoved,
    required super.child,
  });

  final AnimationController away;
  final double? step;
  final int order;
  final bool glides;
  final ValueChanged<double> onMoved;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGlide(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlide).widget = this;
}

// Draws a card of a lazy list where it was as its place in the list changes,
// and then on its way to the new one. Only the drawing moves: the card is hit,
// and measured, where it goes.
class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this._widget) : _order = _widget.order;

  _Glide _widget;
  set widget(_Glide value) {
    _widget = value;
    markNeedsPaint();
  }

  // The order the card was last drawn in, and where.
  int _order;
  double? _place;
  // The way still to go, in the frame that finds the card moved.
  double? _found;

  double? _placeInList() {
    RenderObject? node = this;
    while (node != null) {
      final data = node.parentData;
      if (data is SliverMultiBoxAdaptorParentData) return data.layoutOffset;
      node = node.parent;
    }
    return null;
  }

  double get _away => _found ?? _widget.away.value;

  // The same as drawn: in whole steps, where the cards move in them.
  double get _shown => switch (_widget.step) {
    final step? when step > 0 => (_away / step).roundToDouble() * step,
    _ => _away,
  };

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widget.away.addListener(_moved);
  }

  @override
  void detach() {
    _widget.away.removeListener(_moved);
    super.detach();
  }

  void _moved() {
    markNeedsPaint();
    // A screen reader finds the card where it is drawn.
    markNeedsSemanticsUpdate();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final place = _placeInList();
    final last = _place;
    if (_widget.order != _order) {
      _order = _widget.order;
      if (_widget.glides && place != null && last != null && place != last) {
        final away = _away + last - place;
        _found = away;
        WidgetsBinding.instance
          ..addPostFrameCallback((_) {
            if (_found != away) return;
            _found = null;
            _widget.onMoved(away);
          })
          ..ensureVisualUpdate();
      }
    }
    _place = place;
    super.paint(context, offset.translate(0, _shown));
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(0, _shown, 0, 1);
}

// Comes to rest at the start of a column, where it [rests] at all. Both are
// asked for anew: a scroll view keeps its first physics as the board resizes.
class _ColumnPhysics extends ScrollPhysics {
  const _ColumnPhysics({required this.step, required this.rests, super.parent});

  final double Function() step;
  final bool Function() rests;

  @override
  _ColumnPhysics applyTo(ScrollPhysics? ancestor) =>
      _ColumnPhysics(step: step, rests: rests, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (!rests()) return null;
    final step = this.step();
    if (step <= 0 ||
        (velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final column = position.pixels / step;
    final to =
        (velocity.abs() > tolerance.velocity
                ? (column + 0.5 * velocity.sign).roundToDouble() * step
                : column.roundToDouble() * step)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (to == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      to,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
