// What people do with a table's columns at its headings: they drag an edge or a
// heading, or press keys, and a screen reader has the same as actions.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../drag_escape.dart';
import '../localizations.dart';
import '../motion.dart';
import '../table_columns.dart' show RawTableColumn, RawTableLayout;
import 'announce.dart';
import 'browser_menu.dart';
import 'column_layout.dart';
import 'control_click.dart';
import 'double_click.dart';

/// Changes the columns of the table that this state builds.
mixin ColumnHandling<W extends StatefulWidget>
    on State<W>, TickerProviderStateMixin<W> {
  /// What the app gives now.
  List<RawTableColumn> get columns;

  /// See [columns].
  RawTableLayout get layout;

  /// See [columns].
  ValueChanged<RawTableLayout>? get onLayoutChanged;

  /// Which of the [columns] stay at a side, as in [ColumnLayout.zones].
  List<int> get zones => const [];

  /// How much narrower each of the [columns] may be, as in [ColumnLayout.gives].
  List<double> get gives => const [];

  /// Whether the column [i] moves as the table scrolls sideways.
  bool scrolls(int i) => true;

  /// See [columns].
  bool get moveAfterHold;

  /// Whether a right click on a heading asks for the menu of columns, and a
  /// finger that holds one without moving it.
  bool get pointersAsk => false;

  /// See [columns].
  RawMotion get motion;

  /// Scrolls the table sideways.
  ScrollController get sideways;

  /// The widths, the order and the places of the columns now.
  late final model = ColumnLayout(columns, layout, zones: zones, gives: gives);

  /// The column whose edge is held; null for none.
  final dragging = ValueNotifier<int?>(null);
  int? _moving;

  /// The id of the column that is being moved; null for none.
  final movingId = ValueNotifier<String?>(null);
  final _clicks = DoubleClick();
  // Where the pointer took the edge or the heading, how wide the column was or where it started, and where the pointer is now.
  double _from = 0, _was = 0, _x = 0;
  // The columns on their way to their places, by index.
  final _glides = <int, AnimationController>{};
  // Scrolls on while the pointer is past a side of the table.
  late final _on = createTicker(_scrollOn);
  Duration _last = Duration.zero;

  /// Takes the columns and the layout of the widget, whose columns were [old]
  /// before.
  void syncColumns(List<RawTableColumn> old) {
    if (!listEquals(
      [for (final column in columns) column.id],
      [for (final column in old) column.id],
    )) {
      _still();
    }
    // What is held stays under the pointer, whatever layout the app gives meanwhile.
    _hiding(
      () =>
          model.set(columns, _held ? null : layout, zones: zones, gives: gives),
    );
  }

  // The others make room for a column that [change] shows, and take that of one it hides.
  void _hiding(VoidCallback change) {
    final from = model.places, before = model.hidden.value;
    change();
    if (setEquals(before, model.hidden.value)) return;
    _glideAll(from);
    _leave(before);
  }

  final _headings = <_HeadingState>{};

  // A heading that had the keyboard is hidden: the next one gets it, or the one before.
  void _leave(Set<int> before) {
    final gone = model.hidden.value.difference(before);
    final left = _headings
        .where((one) => gone.contains(one.widget.index) && one.hasKeyboard)
        .firstOrNull;
    if (left == null) return;
    final all = model.all, place = all.indexOf(left.widget.index);
    final next = [...all.skip(place + 1), ...all.take(place).toList().reversed];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final i in next) {
        for (final one in _headings) {
          if (one.widget.index == i && one.takeKeyboard()) return;
        }
      }
    });
  }

  /// Hides the columns or shows them, as people ask for it.
  void show(Iterable<int> which, {required bool on}) {
    _hiding(() => model.show(which, on: on));
    _tell();
    final labels = [for (final i in which) ?model.columns[i].label];
    if (labels.isEmpty) return;
    final words = RawWidgetsLocalizations.of(context), all = labels.join(', ');
    rawAnnounce(
      context,
      on
          ? words.tableColumnShownMessage(all)
          : words.tableColumnHiddenMessage(all),
    );
  }

  /// Whether people can hide the column [i]. They can't hide the last one.
  bool canHide(int i) =>
      onLayoutChanged != null &&
      model.columns[i].hideable &&
      model.order
          .where((j) => model.columns[j].label != '')
          .skip(1)
          .isNotEmpty &&
      !model.hidden.value.contains(i);

  /// Whether people can show the column [i], which is hidden.
  bool canShow(int i) =>
      onLayoutChanged != null &&
      model.columns[i].hideable &&
      model.hidden.value.contains(i);

  // Other columns are there: nothing is held and nothing on its way.
  void _still() {
    _on.stop();
    dragging.value = null;
    _moving = null;
    model.held = null;
    [..._glides.keys].forEach(_home);
    // Its listeners are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _moving == null) movingId.value = null;
    });
  }

  bool get _held => dragging.value != null || _moving != null;

  @override
  void dispose() {
    _on.dispose();
    _clicks.cancel();
    for (final glide in _glides.values) {
      glide.dispose();
    }
    dragging.dispose();
    movingId.dispose();
    model.dispose();
    super.dispose();
  }

  /// Whether people can change the width of the column [i].
  bool canSize(int i) => onLayoutChanged != null && model.columns[i].resizable;

  bool _canMove(int i) => onLayoutChanged != null && model.columns[i].movable;

  double _along(int i, double x) =>
      (Directionality.of(context) == TextDirection.rtl ? -x : x) +
      (scrolls(i) && sideways.hasClients ? sideways.position.pixels : 0);

  // A column that stays at the end grows towards the start.
  int _way(int i) => model.zoneOf(i) > 0 && !scrolls(i) ? -1 : 1;

  void _take(int i, double x) {
    _from = _along(i, x);
    _was = model.widths[i];
    dragging.value = i;
  }

  void _lift(int i, double x) {
    // One that is still on its way is there.
    _home(i);
    _from = _along(i, x);
    _was = model.starts[i];
    _moving = i;
    movingId.value = model.columns[i].id;
    model
      ..held = i
      ..strength = 1
      ..moved();
  }

  void _drag(double x) {
    _x = x;
    final edge = dragging.value, held = _moving;
    if (edge != null) {
      model.size(edge, _was + (_along(edge, x) - _from) * _way(edge));
    } else if (held != null) {
      _shift(held, _was + _along(held, x) - _from);
    } else {
      return;
    }
    if (_past == 0 || !scrolls(edge ?? held!)) {
      _on.stop();
    } else if (!_on.isActive) {
      _last = Duration.zero;
      _on.start();
    }
  }

  // Brings the held column to [start]: a neighbour that it covers by half goes to its other side.
  void _shift(int i, double start) {
    final columns = model, end = start + columns.widths[i];
    bool covered(int by) {
      final place = columns.order.indexOf(i) + by;
      if (place < 0 || place >= columns.order.length) return false;
      final next = columns.order[place];
      if (!columns.columns[next].movable ||
          columns.zoneOf(next) != columns.zoneOf(i)) {
        return false;
      }
      final middle = columns.starts[next] + columns.widths[next] / 2;
      return by > 0 ? end > middle : start < middle;
    }

    for (final by in [1, -1]) {
      while (covered(by)) {
        _swap(i, by);
      }
    }
    columns
      ..shifts[i] = start - columns.starts[i]
      ..moved();
  }

  KeyEventResult _key(int i, KeyEvent event, BuildContext heading) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      _ => 0,
    };
    if (by == 0 || keys.isControlPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (keys.isAltPressed && !keys.isShiftPressed && _canMove(i)) {
      _step(i, by);
    } else if (keys.isShiftPressed && !keys.isAltPressed && canSize(i)) {
      _widen(i, 10.0 * by);
    } else {
      return KeyEventResult.ignored;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (heading.mounted) heading.findRenderObject()?.showOnScreen();
    });
    return KeyEventResult.handled;
  }

  // Whether the column can go [by] places.
  bool _canStep(int i, int by) {
    final columns = model, place = columns.order.indexOf(i) + by;
    return _canMove(i) &&
        place >= 0 &&
        place < columns.order.length &&
        columns.columns[columns.order[place]].movable &&
        columns.zoneOf(columns.order[place]) == columns.zoneOf(i);
  }

  void _step(int i, int by) {
    if (!_canStep(i, by)) return;
    final from = model.places[i]!;
    _swap(i, by);
    _glide(i, from);
    _tell();
    if (model.columns[i].label case final label?) {
      rawAnnounce(
        context,
        RawWidgetsLocalizations.of(context).reorderableListMovedMessage(
          label,
          model.order.indexOf(i) + 1,
          model.order.length,
        ),
      );
    }
  }

  void _widen(int i, double by) {
    model.size(i, model.widths[i] + by);
    _tell();
  }

  // Changes places with the neighbour, which glides there.
  void _swap(int i, int by) {
    final columns = model, order = [...columns.order];
    final place = order.indexOf(i), next = order[place + by];
    final from = columns.starts[next] + (columns.shifts[next] ?? 0);
    order
      ..[place] = next
      ..[place + by] = i;
    columns.arrange(order);
    _glide(next, from);
  }

  // Lets the column [i] glide to its place from [from]. The one that was held gets its own look back on the way.
  void _glide(int i, double from) {
    final columns = model, way = from - columns.starts[i];
    _glides.remove(i)?.dispose();
    final glide = _glides[i] = AnimationController(vsync: this);
    void step() {
      final left = 1 - glide.value;
      columns.shifts[i] = way * left;
      if (columns.held == i) columns.strength = left;
      columns.moved();
    }

    glide.addListener(step);
    step();
    motion.drive(glide, 1, mode: RawMotionScope.of(context)).whenComplete(() {
      if (_glides[i] == glide) _home(i);
    });
  }

  void _home(int i) {
    _glides.remove(i)?.dispose();
    model.shifts.remove(i);
    if (model.held == i && _moving != i) model.held = null;
    model.moved();
  }

  // How far the pointer is past the end of the table, or below 0 past its start.
  double get _past {
    final box = context.findRenderObject()! as RenderBox,
        at = box.globalToLocal(Offset(_x, 0)).dx,
        rtl = Directionality.of(context) == TextDirection.rtl,
        along = rtl ? box.size.width - at : at;
    return along < 0 ? along : math.max(0, along - box.size.width);
  }

  // As a Mac's: 160 points a second at 10 past the side, and faster further out.
  void _scrollOn(Duration now) {
    final seconds = (now - _last).inMicroseconds / 1e6,
        table = sideways.position;
    _last = now;
    final to = (table.pixels + _past.clamp(-60, 60) * 16 * seconds).clamp(
      table.minScrollExtent,
      table.maxScrollExtent,
    );
    if (to == table.pixels) return;
    table.jumpTo(to);
    _drag(_x);
  }

  // Where the held column is, which it leaves for its place.
  void _drop() {
    final held = _moving;
    _on.stop();
    dragging.value = null;
    _moving = null;
    movingId.value = null;
    if (held != null) {
      _glide(held, model.starts[held] + (model.shifts[held] ?? 0));
    }
  }

  void _letGo() {
    if (!_held) return;
    _drop();
    _tell();
  }

  // Escape: the app hears nothing.
  void _putBack() {
    final from = model.places;
    _drop();
    model.set(columns, layout, zones: zones, gives: gives);
    _glideAll(from);
  }

  void _glideAll(Map<int, double> from) {
    for (final MapEntry(key: i, value: start) in from.entries) {
      if (i < model.columns.length &&
          !model.hidden.value.contains(i) &&
          (start - model.starts[i]).abs() > .5) {
        _glide(i, start);
      }
    }
  }

  // The app keeps the layout. What it hasn't taken once it has built goes back.
  void _tell() {
    if (model.settled(layout)) return;
    onLayoutChanged?.call(model.told);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !_held) {
          model.set(columns, layout, zones: zones, gives: gives);
        }
      })
      ..ensureVisualUpdate();
  }

  void _fit(int i) {
    model.size(i, model.fitting(i));
    _tell();
  }

  /// Over the whole table while an edge is held: at a limit the pointer leaves the
  /// edge, and its cursor stays the same.
  Widget cursorOverAll() => ValueListenableBuilder(
    valueListenable: dragging,
    builder: (context, i, _) => i == null
        ? const SizedBox.shrink()
        : _EdgeCursor(table: this, index: i, over: true),
  );

  MouseCursor _cursor(int i) {
    final column = model.columns[i],
        width = model.widths[i],
        rtl =
            (Directionality.of(context) == TextDirection.rtl) == (_way(i) > 0);
    if (width <= column.minWidth) {
      return rtl
          ? SystemMouseCursors.resizeLeft
          : SystemMouseCursors.resizeRight;
    }
    if (width >= column.maxWidth) {
      return rtl
          ? SystemMouseCursors.resizeRight
          : SystemMouseCursors.resizeLeft;
    }
    return SystemMouseCursors.resizeColumn;
  }
}

/// Gives what is in a table its [ColumnHandling].
class ColumnScope extends InheritedWidget {
  /// Round [child].
  const ColumnScope({super.key, required this.state, required super.child});

  /// What changes the columns.
  final ColumnHandling state;

  /// The one round [context].
  static ColumnHandling of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ColumnScope>();
    assert(
      scope != null,
      'A ${context.widget.runtimeType} belongs in a RawTableColumns.',
    );
    return scope!.state;
  }

  @override
  bool updateShouldNotify(ColumnScope old) => false;
}

/// A heading that people move by dragging, by the keyboard and by the actions of
/// a screen reader.
class ColumnHeading extends StatefulWidget {
  /// Round the heading [child] of the column [index].
  const ColumnHeading({
    super.key,
    required this.table,
    required this.index,
    required this.onChooseColumns,
    required this.child,
  });

  /// The table it belongs to.
  final ColumnHandling table;

  /// The column's place in the app's list.
  final int index;

  /// Opens the menu of columns; null for none.
  final void Function(BuildContext heading, String id)? onChooseColumns;

  /// The heading.
  final Widget child;

  @override
  State<ColumnHeading> createState() => _HeadingState();
}

class _HeadingState extends State<ColumnHeading> {
  final _node = FocusNode(
    debugLabel: 'RawTableHeadings',
    canRequestFocus: false,
    skipTraversal: true,
  );

  final _browser = RawBrowserMenuHold();

  bool get _asks => widget.table.pointersAsk && widget.onChooseColumns != null;

  // Behind an open menu too.
  bool get hasKeyboard =>
      _node.enclosingScope?.focusedChild?.ancestors.contains(_node) ?? false;

  bool takeKeyboard() {
    final to =
        _node.traversalDescendants.firstOrNull ??
        _node.descendants.where((node) => node.canRequestFocus).firstOrNull;
    to?.requestFocus();
    return to != null;
  }

  @override
  void initState() {
    super.initState();
    widget.table._headings.add(this);
  }

  @override
  void didUpdateWidget(ColumnHeading old) {
    super.didUpdateWidget(old);
    old.table._headings.remove(this);
    widget.table._headings.add(this);
  }

  @override
  void dispose() {
    widget.table._headings.remove(this);
    _browser.dispose();
    _node.dispose();
    super.dispose();
  }

  // Whether the finger that holds it hasn't moved.
  bool _still = true;

  void _choose() {
    final ColumnHeading(:table, :index) = widget;
    widget.onChooseColumns!(context, table.model.columns[index].id);
  }

  KeyEventResult _key(KeyEvent event) {
    if (widget.onChooseColumns != null && _asksForMenu(event)) {
      _choose();
      return KeyEventResult.handled;
    }
    return widget.table._key(widget.index, event, context);
  }

  // Shift+F10 or the menu key.
  static bool _asksForMenu(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    return event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.contextMenu ||
            event.logicalKey == LogicalKeyboardKey.f10 &&
                keys.isShiftPressed &&
                !keys.isControlPressed &&
                !keys.isAltPressed &&
                !keys.isMetaPressed);
  }

  @override
  Widget build(BuildContext context) {
    final ColumnHeading(:table, :index, :child) = widget;
    if (table.onLayoutChanged == null) return child;
    final heading = Focus(
      focusNode: _node,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(event),
      child: RawDragEscape(
        value: null,
        onEscape: (_) => table._putBack(),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: _gestures(),
          child: ValueListenableBuilder(
            valueListenable: table.model.orders,
            builder: (context, _, child) => MergeSemantics(
              child: Semantics(
                customSemanticsActions: _actions(context),
                child: child,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
    if (!_asks) return heading;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => _browser.hold(true),
      onExit: (_) => _browser.hold(false),
      child: ControlClicks(onTapUp: (_) => _choose(), child: heading),
    );
  }

  Map<CustomSemanticsAction, VoidCallback> _actions(BuildContext context) {
    final ColumnHeading(:table, :index) = widget;
    final move = WidgetsLocalizations.of(context),
        size = RawWidgetsLocalizations.of(context),
        left = Directionality.of(context) == TextDirection.ltr ? -1 : 1;
    return {
      if (table._canStep(index, left))
        CustomSemanticsAction(label: move.reorderItemLeft): () =>
            table._step(index, left),
      if (table._canStep(index, -left))
        CustomSemanticsAction(label: move.reorderItemRight): () =>
            table._step(index, -left),
      if (table.canSize(index)) ...{
        CustomSemanticsAction(label: size.tableColumnWiderLabel): () =>
            table._widen(index, 10),
        CustomSemanticsAction(label: size.tableColumnNarrowerLabel): () =>
            table._widen(index, -10),
      },
      if (table.canHide(index))
        CustomSemanticsAction(label: size.tableColumnHideLabel): () =>
            table.show([index], on: false),
      if (widget.onChooseColumns != null)
        CustomSemanticsAction(label: size.tableColumnsChooseLabel): _choose,
    };
  }

  Map<Type, GestureRecognizerFactory> _gestures() {
    final ColumnHeading(:table, :index) = widget;
    final hold = table.moveAfterHold,
        moves = table._canMove(index),
        asks = _asks;
    const mouse = {PointerDeviceKind.mouse};
    return {
      if (asks)
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (tap) => tap.onSecondaryTapUp = (_) => _choose(),
            ),
      if (moves && !hold)
        HorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              HorizontalDragGestureRecognizer
            >(
              () => HorizontalDragGestureRecognizer(supportedDevices: mouse),
              (drag) => drag
                ..dragStartBehavior = DragStartBehavior.down
                ..onStart = ((start) =>
                    table._lift(index, start.globalPosition.dx))
                ..onUpdate = ((move) => table._drag(move.globalPosition.dx))
                ..onEnd = ((_) => table._letGo())
                ..onCancel = table._letGo,
            ),
      // A finger that goes on at once scrolls the table.
      if (moves || asks)
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              LongPressGestureRecognizer.new,
              (press) => press
                ..supportedDevices = hold
                    ? null
                    : PointerDeviceKind.values.toSet().difference(mouse)
                ..onLongPressStart = ((start) {
                  if (moves) table._lift(index, start.globalPosition.dx);
                })
                ..onLongPressMoveUpdate = ((move) {
                  _still &= move.offsetFromOrigin.distance < kTouchSlop;
                  if (moves) table._drag(move.globalPosition.dx);
                })
                ..onLongPressEnd = ((_) {
                  if (moves) table._letGo();
                  if (asks && _still) _choose();
                  _still = true;
                })
                ..onLongPressCancel = (() {
                  if (moves) table._letGo();
                  _still = true;
                }),
            ),
    };
  }
}

/// The end of a column, which people drag to make it wider.
class ColumnEdge extends StatelessWidget {
  /// The end of the column [index].
  const ColumnEdge({
    super.key,
    required this.table,
    required this.index,
    required this.before,
    required this.after,
    this.builder,
  });

  /// The table it belongs to.
  final ColumnHandling table;

  /// The column's place in the app's list.
  final int index;

  /// How far it reaches into the column, and past it.
  final double before, after;

  /// Draws the edge; null draws nothing.
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  @override
  Widget build(BuildContext context) => RawDragEscape(
    value: null,
    onEscape: (_) => table._putBack(),
    child: _gestures(),
  );

  Widget _gestures() => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      // It is there to be dragged: it moves with the first point.
      HorizontalDragGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
            // Two fingers on a trackpad scroll the table.
            () => HorizontalDragGestureRecognizer(
              supportedDevices: {...PointerDeviceKind.values}
                ..remove(PointerDeviceKind.trackpad),
            ),
            (drag) => drag
              ..dragStartBehavior = DragStartBehavior.down
              ..gestureSettings = const DeviceGestureSettings(touchSlop: 1)
              ..onStart = ((start) =>
                  table._take(index, start.globalPosition.dx))
              ..onUpdate = ((move) => table._drag(move.globalPosition.dx))
              ..onEnd = ((_) => table._letGo())
              ..onCancel = table._letGo,
          ),
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (tap) => tap
              ..onTapUp = ((up) {
                if (table._clicks.isSecond(index, mouse: true)) {
                  table._fit(index);
                }
              }),
          ),
    },
    child: _EdgeCursor(
      table: table,
      index: index,
      child: switch (builder) {
        null => null,
        final build => Padding(
          // In the middle of what is as far on both sides of the column's end.
          padding: EdgeInsetsDirectional.only(
            start: math.max(0, before - after),
            end: math.max(0, after - before),
          ),
          child: Center(
            child: ValueListenableBuilder(
              valueListenable: table.dragging,
              builder: (context, dragged, _) =>
                  build(context, {if (dragged == index) WidgetState.dragged}),
            ),
          ),
        ),
      },
    ),
  );
}

// The pointer over an edge. It says which ways the edge can still go, which is known only once the table is laid out: so it is asked for when
// the pointer is there, and nothing is built for it.
class _EdgeCursor extends SingleChildRenderObjectWidget {
  const _EdgeCursor({
    required this.table,
    required this.index,
    this.over = false,
    super.child,
  });

  final ColumnHandling table;
  final int index;

  /// Whether it lies over the whole table, which goes on answering under it.
  final bool over;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeCursor(table, index, opaque: !over);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderEdgeCursor renderObject,
  ) => renderObject.index = index;
}

class _RenderEdgeCursor extends RenderMouseRegion {
  _RenderEdgeCursor(this.table, this.index, {required super.opaque});

  final ColumnHandling table;
  int index;

  @override
  MouseCursor get cursor => table._cursor(index);
}
