import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'scroll_bar.dart';

/// What a row of a [Win95Rows] shows.
@immutable
class Win95RowState {
  /// The state of a row.
  const Win95RowState({
    required this.chosen,
    required this.active,
    required this.focused,
    this.kept = false,
  });

  /// Whether it is chosen.
  final bool chosen;

  /// Whether the list has the focus. What is chosen shows only then.
  final bool active;

  /// Whether the row has the focus and shows it.
  final bool focused;

  /// Whether what is chosen shows in grey while the list doesn't have the focus.
  final bool kept;

  /// Whether it is shown as chosen.
  bool get lit => chosen && active;

  /// The colour of the text.
  Color ink(Win95Colors c) => lit
      ? c.onSelection
      : _grey
      ? c.text
      : c.fieldText;

  bool get _grey => chosen && !active && kept;

  /// Draws what is behind a chosen or focused area. With [filled] the line of
  /// the focus is black between its dots, as in a tree; otherwise the selection
  /// shows there.
  void paint(
    Win95Canvas canvas,
    Win95Colors c, {
    Color? color,
    bool filled = true,
  }) {
    final w = canvas.width, h = canvas.height;
    if (lit || chosen && color != null) {
      canvas.rect(0, 0, w, h, color ?? c.selection);
    } else if (_grey) {
      canvas.rect(0, 0, w, h, c.face);
    }
    if (!focused) return;
    if (!lit) {
      canvas.dots(0, 0, w, h, c.fieldText);
    } else if (filled) {
      canvas.dots(0, 0, w, h, c.darkShadow, c.focusOnSelection);
    } else {
      canvas.dots(0, 0, w, h, c.focusOnSelection);
    }
  }
}

/// Rows of the same height in a sunk field, to choose with the mouse and the
/// keyboard, for the list, the table and the tree.
class Win95Rows<T extends Object> extends StatefulWidget {
  /// A row for each of [values].
  const Win95Rows({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.rowHeight,
    required this.rowBuilder,
    this.multiple = false,
    this.alwaysShowsSelection = false,
    this.follows = false,
    this.labelOf,
    this.onActivate,
    this.onPressedAt,
    this.onKey,
    this.expandedOf,
    this.hintOf,
    this.width = 0,
    this.mergeSemantics = true,
    this.head,
    this.headHeight = 0,
    this.background,
    this.mouseCursor,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// The rows, from top to bottom.
  final List<T> values;

  /// The chosen ones.
  final Set<T> selected;

  /// Called with the chosen ones; null when nothing can be chosen.
  final ValueChanged<Set<T>>? onSelected;

  /// The height of a row, in pixels.
  final int rowHeight;

  /// Builds the row at an index.
  final Widget Function(BuildContext context, int index, Win95RowState state)
  rowBuilder;

  /// Whether several can be chosen.
  final bool multiple;

  /// Whether what is chosen stays visible, in grey, while something else has the
  /// focus, for a list that decides what stands beside it. Otherwise it shows only
  /// with the focus.
  final bool alwaysShowsSelection;

  /// Whether the choice goes along with the mouse while its button is held.
  final bool follows;

  /// The text that typed letters find a row by.
  final String Function(T value)? labelOf;

  /// Called for a row with Enter and a double click.
  final ValueChanged<T>? onActivate;

  /// Called before a press chooses a row, with where it was in the row, counted
  /// from the start side; null when it wasn't a pointer. Returns whether the
  /// press was for something else in the row.
  final bool Function(T value, double? at)? onPressedAt;

  /// Called with the keys that the rows don't use, and with the row that they are
  /// for. `go` chooses a row and brings it into view.
  final KeyEventResult Function(KeyEvent event, T row, ValueChanged<T> go)?
  onKey;

  /// Whether a row is open, for a screen reader; null when it can't be.
  final bool? Function(T value)? expandedOf;

  /// What a screen reader adds to a row.
  final String? Function(T value)? hintOf;

  /// How wide the rows are at least, in pixels. In less room they scroll
  /// sideways.
  final int width;

  /// Whether a screen reader reads a row as one; false where something in it can
  /// be pressed by itself.
  final bool mergeSemantics;

  /// What stands above the rows and scrolls with them sideways.
  final Widget? head;

  /// The height of [head], in pixels.
  final int headHeight;

  /// The colour of the field; null is the theme's.
  final Color? background;

  /// The mouse cursor over the rows.
  final MouseCursor? mouseCursor;

  /// Whether the chosen row takes the focus when the rows first appear.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<Win95Rows<T>> createState() => _Win95RowsState<T>();
}

// Scrolls sideways only by hand: a row is as wide as all of them, so bringing it
// into view would move them each time the focus comes.
class _SidewaysController extends ScrollController {
  _SidewaysController() : super(debugLabel: 'Win95Rows sideways');

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SidewaysPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _SidewaysPosition extends ScrollPositionWithSingleContext {
  _SidewaysPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    super.debugLabel,
  });

  @override
  Future<void> ensureVisible(
    RenderObject object, {
    double alignment = 0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
    ScrollPositionAlignmentPolicy alignmentPolicy =
        ScrollPositionAlignmentPolicy.explicit,
    RenderObject? targetRenderObject,
  }) async {}
}

class _Win95RowsState<T extends Object> extends State<Win95Rows<T>> {
  final ScrollController _down = ScrollController(debugLabel: 'Win95Rows'),
      _across = _SidewaysController();
  final Map<T, FocusNode> _nodes = {};
  bool _focused = false;

  // While the mouse holds a row: the one it began on, the one it is at, where the
  // mouse is from the top of the rows, and what scrolls them when it is beyond.
  int? _from, _to;
  double _at = 0;
  Timer? _scrolling;

  @override
  void initState() {
    super.initState();
    if (!widget.autofocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // As any autofocus, unless something else has the focus. A finger has no
      // use for it.
      if (!mounted ||
          widget.values.isEmpty ||
          Win95Theme.isTouched(context) ||
          FocusScope.of(context).focusedChild != null) {
        return;
      }
      _show(math.max(0, widget.values.indexWhere(widget.selected.contains)));
    });
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _scrolling?.cancel();
    _down.dispose();
    _across.dispose();
    super.dispose();
  }

  double get _extent => Win95Grid.of(context).size(widget.rowHeight);

  void _focusChanged(bool focused) {
    FocusManager.instance.removeListener(_focusMoved);
    if (!focused && Win95MenuFocus.isInMenu) {
      // What is chosen keeps its colour while a menu is open.
      FocusManager.instance.addListener(_focusMoved);
      return;
    }
    setState(() => _focused = focused);
  }

  // The focus has left the menu, and not for here, or [_focusChanged] would have
  // heard of it.
  void _focusMoved() {
    if (Win95MenuFocus.isInMenu) return;
    FocusManager.instance.removeListener(_focusMoved);
    setState(() => _focused = false);
  }

  // Chooses [value], brings it into view and gives it the focus.
  void _go(T value, [Set<T>? chosen]) {
    final at = widget.values.indexOf(value);
    if (at < 0) return;
    widget.onSelected?.call(chosen ?? {value});
    _show(at);
  }

  // Brings the row at [at] into view and gives it the focus.
  void _show(int at) {
    final value = widget.values[at];
    final extent = _extent, position = _down.position;
    final top = at * extent, end = top + extent - position.viewportDimension;
    final to = position.pixels > top
        ? top
        : position.pixels < end
        ? end
        : position.pixels;
    if (to != position.pixels) {
      position.jumpTo(
        to.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    }
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _nodes[value]?.requestFocus())
      ..ensureVisualUpdate();
  }

  bool _pressedAt(T value, double? at) {
    if (!widget.onPressedAt!(value, at)) return false;
    // The keys go on from what is chosen, not from here.
    final chosen = widget.values.where(widget.selected.contains).firstOrNull;
    if (at != null) _nodes[chosen]?.requestFocus();
    return true;
  }

  int? _rowAt(PointerEvent event) {
    final row = ((_down.offset + event.localPosition.dy) / _extent).floor();
    return row < widget.values.length ? row : null;
  }

  // The right button chooses the row that its menu is for, unless that is one of
  // several chosen ones. In a plain list it chooses nothing.
  void _chooseForMenu(PointerDownEvent event) {
    final row = _rowAt(event);
    if (row == null || widget.follows || widget.onSelected == null) return;
    final value = widget.values[row];
    // Now, so that a menu that opens gives the focus back to this row.
    _nodes[value]?.requestFocus();
    if (!widget.selected.contains(value)) widget.onSelected!({value});
  }

  void _hold(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons == kSecondaryButton) {
      _chooseForMenu(event);
      return;
    }
    final keys = HardwareKeyboard.instance;
    if (!widget.follows ||
        widget.onSelected == null ||
        event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return;
    }
    _from = _to = _rowAt(event);
  }

  void _letGo(PointerEvent _) {
    _scrolling?.cancel();
    _from = _to = _scrolling = null;
  }

  void _drag(PointerMoveEvent event) {
    if (_from == null) return;
    _at = event.localPosition.dy;
    _follow();
  }

  // Chooses the row at the mouse, or above and below the rows the next one that
  // can't be seen whole, again and again.
  void _follow() {
    final from = _from;
    if (from == null || !mounted || widget.values.isEmpty) return;
    final position = _down.position, height = position.viewportDimension;
    final top = position.pixels / _extent, bottom = top + height / _extent;
    final above = _at < 0, below = _at >= height;
    if (above || below) {
      _scrolling ??= Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => _follow(),
      );
    } else {
      _scrolling?.cancel();
      _scrolling = null;
    }
    final row = above
        ? (top - 0.01).ceil() - 1
        : below
        ? (bottom + 0.01).floor()
        : (top + _at / _extent).floor();
    final to = row.clamp(0, widget.values.length - 1);
    if (to == _to) return;
    _to = to;
    _go(
      widget.values[to],
      widget.multiple
          ? {
              ...widget.values.getRange(
                math.min(from, to),
                math.max(from, to) + 1,
              ),
            }
          : null,
    );
  }

  // The row the keys go on from.
  int get _current {
    for (final (i, value) in widget.values.indexed) {
      if (_nodes[value]?.hasPrimaryFocus ?? false) return i;
    }
    return widget.values.indexWhere(widget.selected.contains);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance, values = widget.values;
    if (event is KeyUpEvent ||
        values.isEmpty ||
        widget.onSelected == null ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final current = math.max(0, _current);
    final own =
        widget.onKey?.call(event, values[current], _go) ??
        KeyEventResult.ignored;
    if (own != KeyEventResult.ignored) return own;
    final page = math.max(
      1,
      (_down.position.viewportDimension / _extent + 0.01).floor() - 1,
    );
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => values.length - 1,
      LogicalKeyboardKey.pageUp => current - page,
      LogicalKeyboardKey.pageDown => current + page,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _go(values[to.clamp(0, values.length - 1)]);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    // With a finger a list never has the focus, and what is chosen still counts.
    final active = _focused || Win95Theme.isTouched(context);
    final list = Win95DotOrigin(
      control: context,
      child: Listener(
        onPointerDown: _hold,
        onPointerMove: _drag,
        onPointerUp: _letGo,
        onPointerCancel: _letGo,
        child: ListView.builder(
          controller: _down,
          primary: false,
          padding: EdgeInsets.zero,
          itemCount: widget.values.length,
          itemExtent: _extent,
          itemBuilder: (context, index) {
            final value = widget.values[index];
            return RawListSelectionItem<T>(
              key: ValueKey(value),
              value: value,
              builder: (context, row) => _Row(
                details: row,
                register: (node) =>
                    node == null ? _nodes.remove(value) : _nodes[value] = node,
                enabled: widget.onSelected != null,
                onPressedAt: widget.onPressedAt == null
                    ? null
                    : (at) => _pressedAt(value, at),
                expanded: widget.expandedOf?.call(value),
                hint: widget.hintOf?.call(value),
                mouseCursor: widget.mouseCursor,
                mergeSemantics: widget.mergeSemantics,
                builder: (context, {required focused}) => widget.rowBuilder(
                  context,
                  index,
                  Win95RowState(
                    chosen: row.selected,
                    active: active,
                    focused: focused,
                    kept: widget.alwaysShowsSelection,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            widget.background ?? c.field,
          )
          ..edge(Win95Edge.field, c),
        child: CustomSingleChildLayout(
          delegate: _Room(
            rows: widget.values.length * _extent,
            head: grid.size(widget.headHeight),
            width: grid.size(widget.width),
            edges: grid.size(4),
            bar: grid.size(win95ScrollBarWidth),
          ),
          child: Padding(
            padding: EdgeInsets.all(grid.size(2)),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onFocusChange: _focusChanged,
              onKeyEvent: _key,
              child: RawListSelection<T>(
                values: widget.values,
                selected: widget.selected,
                onChanged: widget.onSelected,
                multiple: widget.multiple,
                labelOf: widget.labelOf,
                onActivate: widget.onActivate,
                child: Win95ScrollArea(
                  controller: _down,
                  horizontalController: _across,
                  step: _extent,
                  child: LayoutBuilder(
                    builder: (context, room) => SingleChildScrollView(
                      controller: _across,
                      primary: false,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: math.max(room.maxWidth, grid.size(widget.width)),
                        height: room.maxHeight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ?widget.head,
                            Expanded(child: list),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// As large as there is room; where nothing limits it, as large as all rows, with
// the bar below them that less width needs.
class _Room extends SingleChildLayoutDelegate {
  const _Room({
    required this.rows,
    required this.head,
    required this.width,
    required this.edges,
    required this.bar,
  });

  final double rows, head, width, edges, bar;

  @override
  Size getSize(BoxConstraints constraints) {
    final wide = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : width + edges;
    if (constraints.hasBoundedHeight) {
      return constraints.constrain(Size(wide, constraints.maxHeight));
    }
    final across = width + edges > wide + 0.01;
    return constraints.constrain(
      Size(wide, rows + head + edges + (across ? bar : 0)),
    );
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(getSize(constraints));

  @override
  bool shouldRelayout(_Room old) =>
      rows != old.rows ||
      head != old.head ||
      width != old.width ||
      edges != old.edges ||
      bar != old.bar;
}

// One row: the mouse chooses it as it is pressed, a finger when it is let go.
class _Row extends StatefulWidget {
  const _Row({
    required this.details,
    required this.register,
    required this.enabled,
    required this.onPressedAt,
    required this.expanded,
    required this.hint,
    required this.mouseCursor,
    required this.mergeSemantics,
    required this.builder,
  });

  final RawListSelectionItemDetails details;
  final ValueChanged<FocusNode?> register;
  final bool enabled;
  final bool Function(double? at)? onPressedAt;
  final bool? expanded;
  final String? hint;
  final MouseCursor? mouseCursor;
  final bool mergeSemantics;
  final Widget Function(BuildContext context, {required bool focused}) builder;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  // Where the finger or the mouse is down, from the start side.
  double? _at;
  // Whether the mouse has chosen the row already.
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.register(widget.details.focusNode);
  }

  @override
  void dispose() {
    widget.register(null);
    super.dispose();
  }

  void _choose() {
    if (widget.onPressedAt?.call(_at) ?? false) return;
    widget.details.press();
  }

  void _down(PointerDownEvent event) {
    final width = context.size!.width, x = event.localPosition.dx;
    _at = Directionality.of(context) == TextDirection.rtl ? width - x : x;
    _done =
        widget.enabled &&
        event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryButton;
    // After this event, in which a text field lets go of the focus.
    if (_done) {
      scheduleMicrotask(() {
        if (mounted) _choose();
      });
    }
  }

  void _up(PointerEvent event) => scheduleMicrotask(() {
    _at = null;
    _done = false;
  });

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: RawButton(
      focusNode: widget.details.focusNode,
      focusOnClick: true,
      selected: widget.details.selected,
      semanticSelected: widget.details.selected,
      expanded: widget.expanded,
      semanticHint: widget.hint,
      mergeSemantics: widget.mergeSemantics,
      mouseCursor: widget.mouseCursor ?? SystemMouseCursors.basic,
      onPressed: widget.enabled
          ? () {
              if (!_done) _choose();
            }
          : null,
      builder: (context, states, _) => widget.builder(
        context,
        focused: states.contains(WidgetState.focused),
      ),
    ),
  );
}
