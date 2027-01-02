import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'scroll_bar.dart';
import 'window_scope.dart';

/// Rows of the same height in a field with scroll bars, to choose with the mouse
/// and the keyboard, for the list, the table and the tree.
class MacOs9Rows<T extends Object> extends StatefulWidget {
  /// A row for each of [values].
  const MacOs9Rows({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.rowHeight,
    required this.rowBuilder,
    this.multiple = false,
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
    this.corner,
    this.ground,
    this.enabled = true,
    this.hasFrame = true,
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
  final Widget Function(BuildContext context, int index, {required bool chosen})
  rowBuilder;

  /// Whether several can be chosen.
  final bool multiple;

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

  /// Called with the keys that the rows don't use, and the row that has the
  /// focus. `go` chooses a row and brings it into view.
  final KeyEventResult Function(KeyEvent event, T? row, ValueChanged<T> go)?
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

  /// What stands above the rows and scrolls with them sideways. Its last line is
  /// that of the scroll bar.
  final Widget? head;

  /// The height of the [head], in pixels.
  final int headHeight;

  /// What stands beside the [head], over the scroll bar.
  final Widget? corner;

  /// Draws what is behind the rows and below them, and scrolls with them
  /// sideways; null is the colour of a field.
  final MacOs9PainterCallback? ground;

  /// Whether it can be used. Otherwise it has a grey line round it.
  final bool enabled;

  /// Whether there is a line round it. Without one it fills a window, whose own
  /// line it shares.
  final bool hasFrame;

  /// The mouse cursor over the rows.
  final MouseCursor? mouseCursor;

  /// Whether the chosen row takes the focus when the rows first appear.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<MacOs9Rows<T>> createState() => _MacOs9RowsState<T>();
}

// Scrolls sideways only by hand: a row is as wide as all of them, so bringing it
// into view would move them each time the focus comes.
class _SidewaysController extends ScrollController {
  _SidewaysController() : super(debugLabel: 'MacOs9Rows sideways');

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

class _MacOs9RowsState<T extends Object> extends State<MacOs9Rows<T>> {
  final ScrollController _down = ScrollController(debugLabel: 'MacOs9Rows'),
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
          MacOs9Theme.isTouched(context) ||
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

  double get _extent => MacOs9Grid.of(context).size(widget.rowHeight);

  void _focusChanged(bool focused) {
    FocusManager.instance.removeListener(_focusMoved);
    if (!focused && MacOs9MenuFocus.isInMenu) {
      // The lines of the focus stay while a menu is open.
      FocusManager.instance.addListener(_focusMoved);
      return;
    }
    setState(() => _focused = focused);
  }

  // The focus is no longer where it was in a menu, and not here, or
  // [_focusChanged] would have heard of it.
  void _focusMoved() {
    if (MacOs9MenuFocus.isInMenu) return;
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

  // The keys for a page and for both ends scroll, and leave what is chosen.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        widget.values.isEmpty ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final own =
        widget.onKey?.call(
          event,
          _nodes.entries
              .where((entry) => entry.value.hasFocus)
              .firstOrNull
              ?.key,
          _go,
        ) ??
        KeyEventResult.ignored;
    if (own != KeyEventResult.ignored) return own;
    final position = _down.position;
    final page = math.max(_extent, position.viewportDimension - _extent);
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.home => position.minScrollExtent,
      LogicalKeyboardKey.end => position.maxScrollExtent,
      LogicalKeyboardKey.pageUp => position.pixels - page,
      LogicalKeyboardKey.pageDown => position.pixels + page,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    position.jumpTo(
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    return KeyEventResult.handled;
  }

  Widget _list() => Listener(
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
            child: widget.rowBuilder(context, index, chosen: row.selected),
          ),
        );
      },
    ),
  );

  // The rows, the head and the scroll bars, which share their lines with the
  // frame, in an area of [room].
  Widget _inside(BuildContext context, Size room) {
    final grid = MacOs9Grid.of(context);
    // Without its frame it is laid out as if the frame were outside.
    final out = widget.hasFrame ? 0 : 2;
    final w = grid.round(room.width) + 2 * out,
        h = grid.round(room.height) + 2 * out;
    final bars = !MacOs9Theme.isTouched(context);
    final wide = bars ? w - macOs9BarWidth - 3 : w - 4;
    final across = bars && widget.width > wide;
    final high = across ? h - macOs9BarWidth - 3 : h - 4;
    final rail = w - macOs9BarWidth - 1, foot = h - macOs9BarWidth - 1;
    final top = widget.head == null ? 1 : widget.headHeight + 1;
    // The box in the corner of the window.
    final grow = !widget.hasFrame && MacOs9WindowScope.hasGrowBoxOf(context)
        ? macOs9BarWidth - 1
        : 0;
    Widget at(int x, int y, int w, int h, Widget child) =>
        PositionedDirectional(
          start: grid.size(x - out),
          top: grid.size(y - out),
          width: grid.size(math.max(0, w)),
          height: grid.size(math.max(0, h)),
          child: child,
        );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        at(
          2,
          2,
          wide,
          high,
          SingleChildScrollView(
            controller: _across,
            primary: false,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: grid.size(math.max(0, math.max(wide, widget.width))),
              child: MacOs9Paint(
                painter:
                    widget.ground ??
                    (canvas) => canvas.rect(
                      0,
                      0,
                      canvas.width,
                      canvas.height,
                      MacOs9Theme.of(context).colors.field,
                    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.head case final head?)
                      SizedBox(
                        height: grid.size(math.min(widget.headHeight, high)),
                        child: head,
                      ),
                    Expanded(child: _list()),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (bars) ...[
          if (widget.corner case final corner?)
            at(rail, 2, macOs9BarWidth - 1, widget.headHeight, corner),
          at(
            rail,
            top,
            macOs9BarWidth,
            (across ? foot + 1 : h - 1 - grow) - top,
            MacOs9Scrollbar(controller: _down, step: _extent),
          ),
          if (across)
            at(
              1,
              foot,
              rail,
              macOs9BarWidth,
              MacOs9Scrollbar(controller: _across, axis: Axis.horizontal),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final more = MacOs9Theme.isTouched(context) ? 4 : macOs9BarWidth + 3;
    final isActive = MacOs9WindowScope.isActiveOf(context);
    final joins = widget.head != null && MacOs9WindowScope.hasInfoOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: MacOs9Paint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height, s = c.shades;
          if (!widget.hasFrame) {
            // The head stands right below the grey of the window's info.
            if (joins && isActive) {
              canvas
                ..rect(0, -2, 1, 1, s[15])
                ..rect(1, -2, w - 2, 1, c.face)
                ..rect(0, -1, 1, 1, c.face)
                ..rect(1, -1, w - 1, 1, s[10]);
            } else if (joins) {
              canvas.rect(0, -1, w, 1, c.page);
            }
            return;
          }
          if (widget.enabled && isActive) {
            canvas
              ..rect(0, 0, w - 1, h - 1, s[8])
              ..rect(1, 1, w - 1, h - 1, s[15]);
          }
          if (_focused &&
              isActive &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional) {
            macOs9FocusLines(canvas, 1, 1, w - 2, h - 2, c.focus);
          }
          canvas
            ..rect(2, 2, w - 4, h - 4, c.face)
            ..outline(
              1,
              1,
              w - 2,
              h - 2,
              s[widget.enabled && isActive ? 0 : 5],
            );
        },
        child: CustomSingleChildLayout(
          delegate: _Room(
            Size(
              grid.size(math.max(120, widget.width + more)),
              widget.values.length * _extent + grid.size(widget.headHeight + 4),
            ),
            bar: MacOs9Theme.isTouched(context)
                ? 0
                : grid.size(macOs9BarWidth - 1),
          ),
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
              child: macOs9WithoutBars(
                context,
                LayoutBuilder(
                  builder: (context, room) => _inside(context, room.biggest),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// As large as there is room; without an end to it, as large as what is in it,
// and the bar under rows that are wider than the room.
class _Room extends SingleChildLayoutDelegate {
  const _Room(this.natural, {required this.bar});

  final Size natural;
  final double bar;

  @override
  Size getSize(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : natural.width,
      constraints.hasBoundedHeight
          ? constraints.maxHeight
          : natural.height + (constraints.maxWidth < natural.width ? bar : 0),
    ),
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(getSize(constraints));

  @override
  bool shouldRelayout(_Room oldDelegate) =>
      natural != oldDelegate.natural || bar != oldDelegate.bar;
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
    required this.child,
  });

  final RawListSelectionItemDetails details;
  final ValueChanged<FocusNode?> register;
  final bool enabled;
  final bool Function(double? at)? onPressedAt;
  final bool? expanded;
  final String? hint;
  final MouseCursor? mouseCursor;
  final bool mergeSemantics;
  final Widget child;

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
      builder: (context, _, child) => child!,
      child: widget.child,
    ),
  );
}
