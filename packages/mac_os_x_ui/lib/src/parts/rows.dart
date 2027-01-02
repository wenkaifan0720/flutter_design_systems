import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/theme.dart';
import 'scroll_bar.dart';

/// Rows of the same height in a frame, to choose with the mouse and the keyboard,
/// for the list and the table.
class MacOsXRowsView<T extends Object> extends StatefulWidget {
  /// A row for each of [values].
  const MacOsXRowsView({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.rowHeight,
    required this.rowBuilder,
    this.multiple = false,
    this.labelOf,
    this.onActivate,
    this.width = 0,
    this.headBuilder,
    this.background,
    this.mouseCursor,
    this.autofocus = false,
    this.isFramed = true,
    this.semanticLabel,
  });

  /// The rows, from top to bottom.
  final List<T> values;

  /// The chosen ones.
  final Set<T> selected;

  /// Called with the chosen ones; null when nothing can be chosen.
  final ValueChanged<Set<T>>? onSelected;

  /// The height of a row.
  final double rowHeight;

  /// Builds the row at an index.
  final Widget Function(BuildContext context, int index, {required bool isLit})
  rowBuilder;

  /// Whether several can be chosen.
  final bool multiple;

  /// The text that typed letters find a row by.
  final String Function(T value)? labelOf;

  /// Called for a row with Enter and a double click.
  final ValueChanged<T>? onActivate;

  /// How wide the rows are at least. In less room they scroll sideways.
  final double width;

  /// Builds what stands above the rows and goes along with them sideways, as wide
  /// as they are or as the frame; null for nothing.
  final Widget Function(BuildContext context, double width)? headBuilder;

  /// The colour behind the rows; null is the theme's.
  final Color? background;

  /// The mouse cursor over the rows.
  final MouseCursor? mouseCursor;

  /// Whether the chosen row takes the focus when the rows first appear.
  final bool autofocus;

  /// Whether it has a line round it.
  final bool isFramed;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<MacOsXRowsView<T>> createState() => _MacOsXRowsViewState<T>();
}

// Scrolls sideways only by hand: a row is as wide as all of them, so bringing it
// into view would move them each time the focus comes.
class _SidewaysController extends ScrollController {
  _SidewaysController() : super(debugLabel: 'MacOsXRowsView sideways');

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

class _MacOsXRowsViewState<T extends Object> extends State<MacOsXRowsView<T>> {
  final ScrollController _down = ScrollController(debugLabel: 'MacOsXRowsView'),
      _across = _SidewaysController();
  final Map<T, FocusNode> _nodes = {};

  // Whether the keyboard is in the rows and shows it.
  late final RawFocusShown _focus = RawFocusShown((shown) {
    if (shown != _ring) setState(() => _ring = shown);
  });
  bool _ring = false;

  // While the mouse holds a row: the one it began on, the one it is at, where the
  // mouse is from the top of the rows, and what scrolls them when it is beyond.
  int? _from, _to;
  double _at = 0;
  Timer? _scrolling;

  @override
  void initState() {
    super.initState();
    // It hears the first key only if it is there.
    _focus;
    if (!widget.autofocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // As any autofocus, unless something else has the focus. A finger has no
      // use for it.
      if (!mounted ||
          widget.values.isEmpty ||
          MacOsXTheme.isTouched(context) ||
          FocusScope.of(context).focusedChild != null) {
        return;
      }
      _show(math.max(0, widget.values.indexWhere(widget.selected.contains)));
    });
  }

  @override
  void dispose() {
    _scrolling?.cancel();
    _focus.dispose();
    _down.dispose();
    _across.dispose();
    super.dispose();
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
    final extent = widget.rowHeight, position = _down.position;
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

  int? _rowAt(PointerEvent event) {
    final row = ((_down.offset + event.localPosition.dy) / widget.rowHeight)
        .floor();
    return row < widget.values.length ? row : null;
  }

  // The click that opens a menu chooses the row that the menu is for, unless that
  // is one of several chosen ones.
  void _chooseForMenu(PointerDownEvent event) {
    final row = _rowAt(event);
    if (row == null || widget.onSelected == null) return;
    final value = widget.values[row];
    // Now, so that a menu that opens gives the focus back to this row.
    _nodes[value]?.requestFocus();
    if (!widget.selected.contains(value)) widget.onSelected!({value});
  }

  void _hold(PointerDownEvent event) {
    if (_asksForMenu(event)) return _chooseForMenu(event);
    final keys = HardwareKeyboard.instance;
    if (widget.onSelected == null ||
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
    final extent = widget.rowHeight;
    final top = position.pixels / extent, bottom = top + height / extent;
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
        : (top + _at / extent).floor();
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

  // On a Mac these keys only scroll.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance, values = widget.values;
    if (event is KeyUpEvent ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        values.isEmpty ||
        widget.onSelected == null ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final page = math.max(
      1,
      (_down.position.viewportDimension / widget.rowHeight + 0.01).floor() - 1,
    );
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => values.length - 1,
      LogicalKeyboardKey.pageUp => _current - page,
      LogicalKeyboardKey.pageDown => math.max(0, _current) + page,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _go(values[to.clamp(0, values.length - 1)]);
    return KeyEventResult.handled;
  }

  Widget _rowOf(BuildContext context, int index) {
    final value = widget.values[index];
    return RawListSelectionItem<T>(
      key: ValueKey(value),
      value: value,
      builder: (context, row) => _Row(
        details: row,
        register: (node) =>
            node == null ? _nodes.remove(value) : _nodes[value] = node,
        enabled: widget.onSelected != null,
        mouseCursor: widget.mouseCursor,
        child: widget.rowBuilder(context, index, isLit: row.selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    final headBuilder = widget.headBuilder;
    final list = Listener(
      onPointerDown: _hold,
      onPointerMove: _drag,
      onPointerUp: _letGo,
      onPointerCancel: _letGo,
      child: ListView.builder(
        controller: _down,
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: widget.values.length,
        itemExtent: widget.rowHeight,
        itemBuilder: _rowOf,
      ),
    );
    final line = widget.isFramed ? 1.0 : 0.0, inset = 3 - 3 * line;
    final area = MacOsXScrollArea(
      controller: _down,
      horizontalController: _across,
      step: widget.rowHeight,
      child: LayoutBuilder(
        builder: (context, room) => SingleChildScrollView(
          controller: _across,
          primary: false,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(room.maxWidth, widget.width),
            height: room.maxHeight,
            child: list,
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: _focus.onFocusChange,
        onKeyEvent: _key,
        child: MacOsXPaint(
          painter: (canvas) {
            final MacOsXCanvas(size: Size(:width, :height)) = canvas;
            canvas.rect(0, 0, width, height, widget.background ?? c.field);
            if (!widget.isFramed) return;
            final side = canvas.either(
              const Color(0xFFC6C6C6),
              const Color(0xFF0C0C0E),
            );
            canvas
              ..rect(
                0,
                0,
                width,
                1,
                canvas.either(const Color(0xFF7C7C7C), const Color(0xFF000000)),
              )
              ..rect(0, 1, 1, height - 2, side)
              ..rect(width - 1, 1, 1, height - 2, side)
              ..rect(
                0,
                height - 1,
                width,
                1,
                canvas.either(const Color(0xFFDEDEDE), const Color(0xFF4A4C52)),
              );
          },
          foregroundPainter: _ring
              // Inside where there may be no room outside.
              ? (canvas) => canvas.ring(
                  inset,
                  inset,
                  canvas.size.width - 2 * inset,
                  canvas.size.height - 2 * inset,
                  MacOsXRing(c.focus, radius: 1),
                )
              : null,
          child: RawListSelection<T>(
            values: widget.values,
            selected: widget.selected,
            onChanged: widget.onSelected,
            multiple: widget.multiple,
            labelOf: widget.labelOf,
            onActivate: widget.onActivate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (headBuilder != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: line),
                    child: LayoutBuilder(
                      builder: (context, room) => _head(
                        headBuilder(
                          context,
                          math.max(room.maxWidth, widget.width),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      line,
                      headBuilder == null ? line : 0,
                      line,
                      line,
                    ),
                    child: area,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // [head], which goes along with the rows sideways.
  Widget _head(Widget head) => ClipRect(
    child: ListenableBuilder(
      listenable: _across,
      builder: (context, child) {
        final by = _across.hasClients ? _across.offset : 0.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return Transform.translate(
          offset: Offset(rtl ? by : -by, 0),
          child: child,
        );
      },
      child: OverflowBox(
        alignment: AlignmentDirectional.topStart,
        maxWidth: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        child: head,
      ),
    ),
  );
}

// Whether [event] is the click that opens a menu: one of the right button, and on
// a Mac one with Control.
bool _asksForMenu(PointerDownEvent event) =>
    event.kind == PointerDeviceKind.mouse &&
    (event.buttons == kSecondaryButton ||
        event.buttons == kPrimaryButton &&
            defaultTargetPlatform == TargetPlatform.macOS &&
            HardwareKeyboard.instance.isControlPressed);

// One row: the mouse chooses it as it is pressed, a finger when it is let go.
class _Row extends StatefulWidget {
  const _Row({
    required this.details,
    required this.register,
    required this.enabled,
    required this.mouseCursor,
    required this.child,
  });

  final RawListSelectionItemDetails details;
  final ValueChanged<FocusNode?> register;
  final bool enabled;
  final MouseCursor? mouseCursor;
  final Widget child;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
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

  void _down(PointerDownEvent event) {
    _done =
        widget.enabled &&
        event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryButton &&
        !_asksForMenu(event);
    // After this event, in which a text field lets go of the focus.
    if (_done) {
      scheduleMicrotask(() {
        if (mounted) widget.details.press();
      });
    }
  }

  void _up(PointerEvent event) => scheduleMicrotask(() => _done = false);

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
      mouseCursor: widget.mouseCursor ?? SystemMouseCursors.basic,
      onPressed: widget.enabled
          ? () {
              if (!_done) widget.details.press();
            }
          : null,
      builder: (context, _, _) => widget.child,
    ),
  );
}
