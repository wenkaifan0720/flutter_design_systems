/// Columns of a table that people make wider and narrower, and move.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'drag_escape.dart';
import 'internal/announce.dart';
import 'internal/double_click.dart';
import 'localizations.dart';
import 'motion.dart';

/// How wide a column of a [RawTableColumns] is, and what people can do with it.
///
/// {@category Data display}
@immutable
class RawTableColumn {
  /// The column [id].
  const RawTableColumn({
    required this.id,
    this.label,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
  }) : assert(minWidth >= 0 && minWidth <= maxWidth);

  /// Its name in a [RawTableLayout]. Keep it from one version of your app to the
  /// next, so that a layout someone saved still fits.
  final String id;

  /// What a screen reader calls it when a key or an action has moved it. Null:
  /// it says nothing.
  final String? label;

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width.
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Whether people can change its width.
  final bool resizable;

  /// Whether people can move it. One that they can't keeps its place: no other
  /// column goes past it.
  final bool movable;

  /// Whether people can hide it. Your app still can, in the [RawTableLayout].
  final bool hideable;

  /// Whether it is hidden until people show it, or your app does
  /// ([RawTableLayout.withColumn]).
  final bool startsHidden;

  double _within(double width) => width.clamp(minWidth, maxWidth);

  @override
  bool operator ==(Object other) =>
      other is RawTableColumn &&
      other.id == id &&
      other.label == label &&
      other.width == width &&
      other.minWidth == minWidth &&
      other.maxWidth == maxWidth &&
      other.resizable == resizable &&
      other.movable == movable &&
      other.hideable == hideable &&
      other.startsHidden == startsHidden;

  @override
  int get hashCode => Object.hash(
    id,
    label,
    width,
    minWidth,
    maxWidth,
    resizable,
    movable,
    hideable,
    startsHidden,
  );
}

/// The widths and the order that people gave the columns of a table, and which
/// of them they hid.
///
/// Your app keeps it, and can write it down with [toJson].
///
/// {@category Data display}
@immutable
class RawTableLayout {
  /// Nothing changed yet, unless you say what is.
  const RawTableLayout({
    this.order = const [],
    this.widths = const {},
    this.room,
    this.shown = const {},
  });

  /// The layout that [toJson] wrote. What it doesn't know it passes over.
  factory RawTableLayout.fromJson(Map<String, Object?> json) {
    final room = json['room'];
    return RawTableLayout(
      order: [
        if (json['order'] case final List<Object?> ids) ...ids.whereType(),
      ],
      widths: {
        if (json['widths'] case final Map<Object?, Object?> all)
          for (final MapEntry(:key, :value) in all.entries)
            if (key is String && value is num && value.isFinite && value >= 0)
              key: value.toDouble(),
      },
      room: room is num && room.isFinite ? room.toDouble() : null,
      shown: {
        if (json['shown'] case final Map<Object?, Object?> all)
          for (final MapEntry(:key, :value) in all.entries)
            if (key is String && value is bool) key: value,
      },
    );
  }

  /// The ids of the columns in the order they show. A column that isn't in it
  /// stands after the one your app gives before it.
  final List<String> order;

  /// The width of a column by its id.
  final Map<String, double> widths;

  /// How much room the columns had when they got their [widths]. If they filled
  /// it, they fill a wider or narrower table too.
  final double? room;

  /// The columns that people hid or showed, by their ids: false for one that is
  /// hidden, and true for one that started hidden
  /// ([RawTableColumn.startsHidden]) and isn't any more. The others are as they
  /// started.
  ///
  /// A hidden column keeps its place in [order] and its width in [widths]. When
  /// all are hidden, the table shows the first one your app gives.
  final Map<String, bool> shown;

  /// This layout with the column [id] shown or hidden, as people do it.
  ///
  /// If the columns filled the table, the others share the room that it leaves
  /// or takes, each the same. A column that is hidden while nobody has changed a
  /// width leaves its room to those without a [RawTableColumn.width].
  RawTableLayout withColumn(String id, {required bool shown}) {
    final own = widths[id],
        others = [
          for (final other in widths.keys)
            if (other != id && (this.shown[other] ?? true)) other,
        ],
        taken = others.fold<double>(0, (sum, other) => sum + widths[other]!),
        was = own != null && (this.shown[id] ?? true);
    final fills =
        own != null &&
        was != shown &&
        room != null &&
        others.isNotEmpty &&
        (taken + (was ? own : 0) - room!).abs() < .5;
    final to = {...widths};
    if (fills) {
      var left = shown ? -own : own;
      // Those that come down to nothing stay there, and the rest give more.
      for (var open = others; open.isNotEmpty && left != 0;) {
        final each = left / open.length;
        left = 0;
        for (final other in open) {
          final width = to[other]! + each;
          if (width < 0) left += width;
          to[other] = math.max(0, width);
        }
        open = [
          for (final other in open)
            if (to[other]! > 0) other,
        ];
      }
    }
    return RawTableLayout(
      order: order,
      widths: to,
      room: room,
      shown: {...this.shown, id: shown},
    );
  }

  /// The layout as JSON.
  Map<String, Object?> toJson() => {
    'order': order,
    'widths': widths,
    'room': ?room,
    if (shown.isNotEmpty) 'shown': shown,
  };

  @override
  bool operator ==(Object other) =>
      other is RawTableLayout &&
      listEquals(other.order, order) &&
      mapEquals(other.widths, widths) &&
      other.room == room &&
      mapEquals(other.shown, shown);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(order),
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in widths.entries)
        Object.hash(key, value),
    ]),
    room,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in shown.entries)
        Object.hash(key, value),
    ]),
  );
}

/// Round a table whose columns people can make wider and narrower, and move.
///
/// In [child], put a [RawTableLine] round the row of headings and round each row
/// of the table, a [RawTableHeadings] in the first and a [RawTableCells] in the
/// others. Where the columns need more room than there is, all scroll sideways.
///
/// A mouse drags a heading to move its column, a finger after a hold. On one that
/// has the keyboard, Alt (Option on a Mac) with the left or right arrow does, and
/// Shift with them makes it wider or narrower. Escape puts back what is held. A
/// screen reader has the same as actions. No cell is built again meanwhile.
///
/// ```dart
/// RawTableColumns(
///   columns: const [
///     RawTableColumn(id: 'name'),
///     RawTableColumn(id: 'size', width: 80),
///   ],
///   layout: layout,
///   onLayoutChanged: keepLayout,
///   child: Column(
///     children: [
///       const RawTableLine(
///         child: RawTableHeadings(children: [Text('Name'), Text('Size')]),
///       ),
///       for (final file in files)
///         RawTableLine(
///           child: RawTableCells(
///             children: [Text(file.name), Text(file.size)],
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawTableColumns extends StatefulWidget {
  /// Lays out the lines in [child] by [columns] and [layout].
  const RawTableColumns({
    super.key,
    required this.columns,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.moveAfterHold = false,
    this.heldDecoration,
    this.heldOpacity = .5,
    this.heldOffset = Offset.zero,
    this.motion = const RawMotion.timed(
      duration: Duration(milliseconds: 100),
      curve: Curves.easeOut,
    ),
    required this.child,
  });

  /// The columns, in the order of the cells in each line.
  final List<RawTableColumn> columns;

  /// The widths and the order people chose, as [onLayoutChanged] gave them. While
  /// an edge is held, a new one waits until it is let go.
  final RawTableLayout layout;

  /// Called with the new layout when an edge or a heading is let go, and at a
  /// key, but not when Escape puts it back. Null: people can't change anything.
  final ValueChanged<RawTableLayout>? onLayoutChanged;

  /// What a line keeps free beside its cells.
  final EdgeInsetsGeometry padding;

  /// Scrolls the table sideways from outside.
  final ScrollController? controller;

  /// Whether a mouse has to hold a heading too before it moves, as a finger
  /// does: for a design system in which a mouse does what a finger does, as on an
  /// iPad.
  final bool moveAfterHold;

  /// Painted behind the cells of a column while it is moved, in each line and on
  /// to the table's end: the colour of a card, or the lines at a column's sides. A
  /// line of another colour can have its own ([RawTableLine.heldDecoration]).
  final Decoration? heldDecoration;

  /// How opaque a column is while it is moved: 1 for a card, less where the
  /// others should show through.
  final double heldOpacity;

  /// How far off their line the cells of a column are while it is moved, for one
  /// that is lifted; the [heldDecoration] stays on the line.
  final Offset heldOffset;

  /// How the columns glide to their new places.
  final RawMotion motion;

  /// The table.
  final Widget child;

  /// The id of the column that is being moved in the table round [context], for
  /// its heading to look held down; null while there is none.
  static ValueListenable<String?> movingOf(BuildContext context) =>
      _Scope.of(context)._movingId;

  /// The columns of the table round [context] in their order, the hidden ones
  /// too, for a menu that hides and shows them.
  static List<RawTableColumnChoice> choicesOf(BuildContext context) {
    final table = _Scope.of(context);
    return [
      for (final i in table._columns.all)
        RawTableColumnChoice._(
          table._columns.columns[i],
          shown: !table._columns.hidden.value.contains(i),
          onPressed: table._canHide(i)
              ? () => table._show([i], on: false)
              : table._canShow(i)
              ? () => table._show([i], on: true)
              : null,
        ),
    ];
  }

  /// Shows all columns of the table round [context] that people can show; null
  /// when none of them is hidden.
  static VoidCallback? showAllOf(BuildContext context) {
    final table = _Scope.of(context),
        away = table._columns.all.where(table._canShow).toList();
    return away.isEmpty ? null : () => table._show(away, on: true);
  }

  @override
  State<RawTableColumns> createState() => _RawTableColumnsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [
          for (final column in columns) column.id,
        ]),
      )
      ..add(
        DiagnosticsProperty<RawTableLayout>(
          'layout',
          layout,
          defaultValue: const RawTableLayout(),
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTableLayout>?>.has(
          'onLayoutChanged',
          onLayoutChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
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
      ..add(
        FlagProperty(
          'moveAfterHold',
          value: moveAfterHold,
          ifTrue: 'moves after a hold',
        ),
      )
      ..add(
        DiagnosticsProperty<Decoration>(
          'heldDecoration',
          heldDecoration,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('heldOpacity', heldOpacity, defaultValue: .5))
      ..add(
        DiagnosticsProperty<Offset>(
          'heldOffset',
          heldOffset,
          defaultValue: Offset.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.timed(
            duration: Duration(milliseconds: 100),
            curve: Curves.easeOut,
          ),
        ),
      );
  }
}

/// A column in a menu that hides and shows the columns of a table:
/// [RawTableColumns.choicesOf].
///
/// {@category Data display}
@immutable
class RawTableColumnChoice {
  const RawTableColumnChoice._(
    this.column, {
    required this.shown,
    required this.onPressed,
  });

  /// The column.
  final RawTableColumn column;

  /// Whether it shows now.
  final bool shown;

  /// Hides it if it shows, and shows it if it doesn't; null for a column that
  /// stays as it is: one that isn't [RawTableColumn.hideable], and the last one
  /// that shows.
  final VoidCallback? onPressed;
}

class _RawTableColumnsState extends State<RawTableColumns>
    with TickerProviderStateMixin {
  late final _Columns _columns = _Columns(widget.columns, widget.layout);
  // The column whose edge is held, and the one that is moved.
  final _dragging = ValueNotifier<int?>(null);
  int? _moving;
  final _movingId = ValueNotifier<String?>(null);
  final _clicks = DoubleClick();
  ScrollController? _own;
  // Where the pointer took the edge or the heading, how wide the column was or where it started, and where the pointer is now.
  double _from = 0, _was = 0, _x = 0;
  // The columns on their way to their places, by index.
  final _glides = <int, AnimationController>{};
  // Scrolls on while the pointer is past a side of the table.
  late final _on = createTicker(_scrollOn);
  Duration _last = Duration.zero;

  ScrollController get _scroll =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void didUpdateWidget(RawTableColumns old) {
    super.didUpdateWidget(old);
    _look();
    if (!listEquals(
      [for (final column in widget.columns) column.id],
      [for (final column in old.columns) column.id],
    )) {
      _still();
    }
    // What is held stays under the pointer, whatever layout the app gives meanwhile.
    _hiding(() => _columns.set(widget.columns, _held ? null : widget.layout));
  }

  // The others make room for a column that [change] shows, and take that of one it hides.
  void _hiding(VoidCallback change) {
    final from = _columns.places, before = _columns.hidden.value;
    change();
    if (setEquals(before, _columns.hidden.value)) return;
    _glideAll(from);
    _leave(before);
  }

  final _headings = <_HeadingState>{};

  // A heading that had the keyboard is hidden: the next one gets it, or the one before.
  void _leave(Set<int> before) {
    final gone = _columns.hidden.value.difference(before);
    final left = _headings
        .where((one) => gone.contains(one.widget.index) && one.hasKeyboard)
        .firstOrNull;
    if (left == null) return;
    final all = _columns.all, place = all.indexOf(left.widget.index);
    final next = [...all.skip(place + 1), ...all.take(place).toList().reversed];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final i in next) {
        for (final one in _headings) {
          if (one.widget.index == i && one.takeKeyboard()) return;
        }
      }
    });
  }

  // Hides the columns or shows them, as people ask for it.
  void _show(Iterable<int> which, {required bool on}) {
    _hiding(() => _columns.show(which, on: on));
    _tell();
    final labels = [for (final i in which) ?_columns.columns[i].label];
    if (labels.isEmpty) return;
    final words = RawWidgetsLocalizations.of(context), all = labels.join(', ');
    rawAnnounce(
      context,
      on
          ? words.tableColumnShownMessage(all)
          : words.tableColumnHiddenMessage(all),
    );
  }

  // The last column that shows can't be hidden.
  bool _canHide(int i) =>
      widget.onLayoutChanged != null &&
      _columns.columns[i].hideable &&
      _columns.order.length > 1 &&
      !_columns.hidden.value.contains(i);

  bool _canShow(int i) =>
      widget.onLayoutChanged != null &&
      _columns.columns[i].hideable &&
      _columns.hidden.value.contains(i);

  @override
  void initState() {
    super.initState();
    _look();
  }

  void _look() => _columns.look = (
    behind: widget.heldDecoration,
    opacity: widget.heldOpacity,
    offset: widget.heldOffset,
  );

  // Other columns are there: nothing is held and nothing on its way.
  void _still() {
    _on.stop();
    _dragging.value = null;
    _moving = null;
    _columns.held = null;
    [..._glides.keys].forEach(_home);
    // Its listeners are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _moving == null) _movingId.value = null;
    });
  }

  bool get _held => _dragging.value != null || _moving != null;

  @override
  void dispose() {
    _on.dispose();
    _clicks.cancel();
    for (final glide in _glides.values) {
      glide.dispose();
    }
    _dragging.dispose();
    _movingId.dispose();
    _columns.dispose();
    _own?.dispose();
    super.dispose();
  }

  bool _canSize(int i) =>
      widget.onLayoutChanged != null && _columns.columns[i].resizable;

  bool _canMove(int i) =>
      widget.onLayoutChanged != null && _columns.columns[i].movable;

  double _along(double x) =>
      (Directionality.of(context) == TextDirection.rtl ? -x : x) +
      (_scroll.hasClients ? _scroll.position.pixels : 0);

  void _take(int i, double x) {
    _from = _along(x);
    _was = _columns.widths[i];
    _dragging.value = i;
  }

  void _lift(int i, double x) {
    // One that is still on its way is there.
    _home(i);
    _from = _along(x);
    _was = _columns.starts[i];
    _moving = i;
    _movingId.value = _columns.columns[i].id;
    _columns
      ..held = i
      ..strength = 1
      ..moved();
  }

  void _drag(double x) {
    _x = x;
    final edge = _dragging.value, held = _moving;
    if (edge != null) {
      _columns.size(edge, _was + _along(x) - _from);
    } else if (held != null) {
      _shift(held, _was + _along(x) - _from);
    } else {
      return;
    }
    if (_past == 0) {
      _on.stop();
    } else if (!_on.isActive) {
      _last = Duration.zero;
      _on.start();
    }
  }

  // Brings the held column to [start]: a neighbour that it covers by half goes to its other side.
  void _shift(int i, double start) {
    final columns = _columns, end = start + columns.widths[i];
    bool covered(int by) {
      final place = columns.order.indexOf(i) + by;
      if (place < 0 || place >= columns.order.length) return false;
      final next = columns.order[place];
      if (!columns.columns[next].movable) return false;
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
    } else if (keys.isShiftPressed && !keys.isAltPressed && _canSize(i)) {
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
    final columns = _columns, place = columns.order.indexOf(i) + by;
    return _canMove(i) &&
        place >= 0 &&
        place < columns.order.length &&
        columns.columns[columns.order[place]].movable;
  }

  void _step(int i, int by) {
    if (!_canStep(i, by)) return;
    final from = _columns.places[i]!;
    _swap(i, by);
    _glide(i, from);
    _tell();
    if (_columns.columns[i].label case final label?) {
      rawAnnounce(
        context,
        RawWidgetsLocalizations.of(context).reorderableListMovedMessage(
          label,
          _columns.order.indexOf(i) + 1,
          _columns.order.length,
        ),
      );
    }
  }

  void _widen(int i, double by) {
    _columns.size(i, _columns.widths[i] + by);
    _tell();
  }

  // Changes places with the neighbour, which glides there.
  void _swap(int i, int by) {
    final columns = _columns, order = [...columns.order];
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
    final columns = _columns, way = from - columns.starts[i];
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
    widget.motion
        .drive(glide, 1, mode: RawMotionScope.of(context))
        .whenComplete(() {
          if (_glides[i] == glide) _home(i);
        });
  }

  void _home(int i) {
    _glides.remove(i)?.dispose();
    _columns.shifts.remove(i);
    if (_columns.held == i && _moving != i) _columns.held = null;
    _columns.moved();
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
        table = _scroll.position;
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
    _dragging.value = null;
    _moving = null;
    _movingId.value = null;
    if (held != null) {
      _glide(held, _columns.starts[held] + (_columns.shifts[held] ?? 0));
    }
  }

  void _letGo() {
    if (!_held) return;
    _drop();
    _tell();
  }

  // Escape: the app hears nothing.
  void _putBack() {
    final from = _columns.places;
    _drop();
    _columns.set(widget.columns, widget.layout);
    _glideAll(from);
  }

  void _glideAll(Map<int, double> from) {
    for (final MapEntry(key: i, value: start) in from.entries) {
      if (i < _columns.columns.length &&
          !_columns.hidden.value.contains(i) &&
          (start - _columns.starts[i]).abs() > .5) {
        _glide(i, start);
      }
    }
  }

  // The app keeps the layout. What it hasn't taken once it has built goes back.
  void _tell() {
    if (_columns.settled(widget.layout)) return;
    widget.onLayoutChanged?.call(_columns.told);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !_held) _columns.set(widget.columns, widget.layout);
      })
      ..ensureVisualUpdate();
  }

  void _fit(int i) {
    _columns.size(i, _columns.fitting(i));
    _tell();
  }

  @override
  Widget build(BuildContext context) => _Scope(
    state: this,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        Scrollable(
          axisDirection: textDirectionToAxisDirection(
            Directionality.of(context),
          ),
          controller: _scroll,
          viewportBuilder: (context, offset) => _View(
            columns: _columns,
            offset: offset,
            padding: widget.padding.resolve(Directionality.of(context)),
            way: Directionality.of(context),
            child: _Position(offset: offset, child: widget.child),
          ),
        ),
        // At a limit the pointer leaves the edge and keeps its look.
        Positioned.fill(
          child: ValueListenableBuilder(
            valueListenable: _dragging,
            builder: (context, i, _) => i == null
                ? const SizedBox.shrink()
                : _EdgeCursor(table: this, index: i, over: true),
          ),
        ),
      ],
    ),
  );

  MouseCursor _cursor(int i) {
    final column = _columns.columns[i],
        width = _columns.widths[i],
        rtl = Directionality.of(context) == TextDirection.rtl;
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

class _Scope extends InheritedWidget {
  const _Scope({required this.state, required super.child});

  final _RawTableColumnsState state;

  static _RawTableColumnsState of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_Scope>();
    assert(
      scope != null,
      'A ${context.widget.runtimeType} belongs in a RawTableColumns.',
    );
    return scope!.state;
  }

  @override
  bool updateShouldNotify(_Scope old) => false;
}

// How far the table is scrolled sideways.
class _Position extends InheritedWidget {
  const _Position({required this.offset, required super.child});

  final ViewportOffset offset;

  static ViewportOffset of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Position>()!.offset;

  @override
  bool updateShouldNotify(_Position old) => old.offset != offset;
}

// Where the columns are now. The lines listen, and are laid out anew when it changes.
class _Columns extends ChangeNotifier {
  _Columns(this.columns, this._layout) {
    assert(_named(columns));
    _resolve();
  }

  static bool _named(List<RawTableColumn> columns) {
    assert(
      {for (final column in columns) column.id}.length == columns.length,
      'Two columns of a table have the same id.',
    );
    return true;
  }

  List<RawTableColumn> columns;
  RawTableLayout _layout;
  double _room = 0;

  // All columns in their order, and those of them that don't show.
  List<int> all = const [];
  final hidden = ValueNotifier<Set<int>>(const {});

  // The columns as they show; the width of each, and where it starts, in the app's order.
  final orders = ValueNotifier<List<int>>(const []);
  List<int> get order => orders.value;
  set order(List<int> value) {
    if (!listEquals(value, orders.value)) orders.value = value;
  }

  List<double> widths = const [], starts = const [];
  double total = 0;

  // How far a column is from where it starts, while it is moved or on its way; the one that is moved, and how much of its look it has. The
  // lines hear of these from [moves] and only paint.
  _Look look = (behind: null, opacity: 1, offset: Offset.zero);
  final shifts = <int, double>{};
  int? held;
  double strength = 0;
  final moves = _Moves();

  void moved() => moves.tell();

  Map<int, double> get places => {
    for (final i in order) i: starts[i] + (shifts[i] ?? 0),
  };

  // Whether nothing differs from [layout], such as after a press that moved nothing.
  bool settled(RawTableLayout layout) {
    final other = _Columns(columns, layout)..room(_room);
    final same =
        listEquals(other.all, all) &&
        setEquals(other.hidden.value, hidden.value) &&
        listEquals(other.widths, widths);
    other.dispose();
    return same;
  }

  @override
  void dispose() {
    hidden.dispose();
    orders.dispose();
    moves.dispose();
    super.dispose();
  }

  final lines = <_RenderCells>{}, whole = <_RenderLine>{};

  RawTableLayout get now => RawTableLayout(
    order: [for (final i in all) columns[i].id],
    // A hidden one is as wide as it was when it comes back.
    widths: {
      for (final (i, RawTableColumn(:id)) in columns.indexed)
        id: ?hidden.value.contains(i) ? _layout.widths[id] : widths[i],
    },
    room: _room,
    shown: _layout.shown,
  );

  // Until people change a width or a place, the columns go on sharing the room by themselves.
  RawTableLayout get told => _layout.widths.isEmpty ? _layout : now;

  void show(Iterable<int> which, {required bool on}) {
    _layout = which.fold(
      told,
      (layout, i) => layout.withColumn(columns[i].id, shown: on),
    );
    _resolve();
    notifyListeners();
  }

  void set(List<RawTableColumn> columns, RawTableLayout? layout) {
    final same = listEquals(columns, this.columns);
    if (same && (layout == null || layout == _layout)) return;
    assert(_named(columns));
    final before = (order, widths, hidden.value);
    // Columns that change while one is dragged keep the widths they have.
    _layout = layout ?? now;
    this.columns = columns;
    _resolve();
    if (!same ||
        !listEquals(order, before.$1) ||
        !listEquals(widths, before.$2) ||
        !setEquals(hidden.value, before.$3)) {
      notifyListeners();
    }
  }

  // Told while the table is laid out, before its lines are.
  void room(double value) {
    if (value == _room) return;
    _room = value;
    _resolve();
  }

  void size(int i, double width) {
    final to = columns[i]._within(width);
    if (to == widths[i]) return;
    widths[i] = to;
    _layout = now;
    _place();
    notifyListeners();
  }

  void arrange(List<int> order) {
    // The hidden ones keep their places between the others.
    final shown = order.iterator;
    all = [
      for (final i in all)
        hidden.value.contains(i) ? i : (shown..moveNext()).current,
    ];
    _layout = now;
    _place();
    notifyListeners();
  }

  // The width of the widest cell of the column among the lines that are built.
  double fitting(int i) =>
      lines.fold(0, (most, line) => math.max(most, line._wants(i)));

  void _resolve() {
    final known = _layout.widths, room = _layout.room;
    final away = {
      for (final (i, column) in columns.indexed)
        if (!(_layout.shown[column.id] ?? !column.startsHidden)) i,
    };
    // A table without a column would be nothing at all.
    if (columns.isNotEmpty && away.length == columns.length) away.remove(0);
    if (!setEquals(away, hidden.value)) hidden.value = away;
    final there = [
      for (var i = 0; i < columns.length; i++)
        if (!away.contains(i)) i,
    ];
    double? wide(int i) {
      final RawTableColumn(:id, :width, :resizable) = columns[i];
      return resizable ? known[id] ?? width : width ?? known[id];
    }

    // Those that people showed for the first time, among others that have their widths.
    final fresh = {
      if (known.isNotEmpty)
        for (final i in there)
          if (!known.containsKey(columns[i].id) &&
              (_layout.shown[columns[i].id] ?? false))
            i,
    };
    widths = [
      for (final (i, column) in columns.indexed)
        switch (wide(i) ?? (fresh.contains(i) ? 100 : null)) {
          null => 0,
          final width => column._within(width),
        },
    ];
    final open = [
      for (final i in there)
        if (wide(i) == null && !fresh.contains(i)) i,
    ];
    double sum(Iterable<int> of) => of.fold(0, (sum, i) => sum + widths[i]);
    final taken = sum(there);
    // As wide as the layout says they were, before their limits.
    final said = there.fold<double>(
      0,
      (sum, i) =>
          fresh.contains(i) ? sum : sum + (known[columns[i].id] ?? widths[i]),
    );
    if (open.isNotEmpty) {
      // A new one beside others that have their widths isn't squeezed in between them.
      final least = known.isEmpty ? 0.0 : 100.0 * open.length;
      _share(open, math.max(_room - taken, least));
    } else if (room != null && (said - room).abs() < .5) {
      final sizable = [
        for (final i in there)
          if (columns[i].resizable && !fresh.contains(i)) i,
      ];
      _share(sizable, _room - taken + sum(sizable));
    }
    _place();
  }

  // Makes the columns [among] [room] wide together, each by the same more or less, as far as its limits let it.
  void _share(List<int> among, double room) {
    var open = among, left = room;
    while (open.isNotEmpty) {
      final from = open.fold<double>(0, (sum, i) => sum + widths[i]),
          each = (left - from) / open.length;
      final to = {
        for (final i in open) i: columns[i]._within(widths[i] + each),
      };
      // What the limits add or take away in all: those who stop there keep that, and the rest share anew.
      final over =
          to.values.fold<double>(0, (sum, width) => sum + width) - left;
      final next = <int>[];
      for (final MapEntry(key: i, value: width) in to.entries) {
        final own = width - widths[i] - each;
        if (over.abs() < .01 || own * over > 0) {
          widths[i] = width;
          left -= width;
        } else {
          next.add(i);
        }
      }
      open = next;
    }
  }

  void _place() {
    final at = {for (var i = 0; i < columns.length; i++) columns[i].id: i};
    final to = [
      for (final id in {..._layout.order}) ?at[id],
    ];
    // One the layout doesn't know stands after the one the app gives before it.
    for (var i = 0; i < columns.length; i++) {
      if (!to.contains(i)) {
        to.insert(i == 0 ? 0 : to.indexOf(i - 1) + 1, i);
      }
    }
    all = to;
    order = [
      for (final i in to)
        if (!hidden.value.contains(i)) i,
    ];
    starts = List.filled(columns.length, 0);
    total = 0;
    for (final i in order) {
      starts[i] = total;
      total += widths[i];
    }
  }
}

// How a held column looks.
typedef _Look = ({Decoration? behind, double opacity, Offset offset});

extension on _Look {
  // For a layer of it, with [strength] of the way from its place in the table.
  Paint paintAt(double strength) => Paint()
    ..color = Color.from(
      alpha: 1 - (1 - opacity) * strength,
      red: 0,
      green: 0,
      blue: 0,
    );
}

// Paints a decoration, for as long as it is the same with one painter.
class _Behind {
  _Behind(this.changed);

  final VoidCallback changed;
  BoxPainter? _painter;
  Decoration? _of;

  void paint(Canvas canvas, Decoration of, Rect box, TextDirection way) {
    if (of != _of) {
      _painter?.dispose();
      _painter = (_of = of).createBoxPainter(changed);
    }
    _painter!.paint(
      canvas,
      box.topLeft,
      ImageConfiguration(size: box.size, textDirection: way),
    );
  }

  void dispose() => _painter?.dispose();
}

class _Moves extends ChangeNotifier {
  void tell() => notifyListeners();
}

// What the lines are seen through: tells the columns how much room there is, and the scrolling how far it goes.
class _View extends SingleChildRenderObjectWidget {
  const _View({
    required this.columns,
    required this.offset,
    required this.padding,
    required this.way,
    required Widget super.child,
  });

  final _Columns columns;
  final ViewportOffset offset;
  final EdgeInsets padding;
  final TextDirection way;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderView(columns, offset, padding, way);

  @override
  void updateRenderObject(BuildContext context, _RenderView renderObject) =>
      renderObject
        ..offset = offset
        ..padding = padding
        ..way = way;
}

class _RenderView extends RenderProxyBox implements RenderAbstractViewport {
  _RenderView(this._columns, this._offset, this._padding, this._way);

  final _Columns _columns;

  ViewportOffset _offset;
  set offset(ViewportOffset value) {
    if (value == _offset) return;
    _offset = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..moves.removeListener(markNeedsPaint);
    super.detach();
  }

  double get _wide => _columns.total + _padding.horizontal;

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'A table needs a width.');
    _columns.room(constraints.maxWidth - _padding.horizontal);
    super.performLayout();
    _offset
      ..applyViewportDimension(size.width)
      ..applyContentDimensions(0, math.max(0, _wide - size.width));
  }

  final _clip = LayerHandle<ClipRectLayer>();
  late final _behind = _Behind(markNeedsPaint);

  @override
  void dispose() {
    _clip.layer = null;
    _behind.dispose();
    super.dispose();
  }

  // A held column's ground between the lines and under the last one, to the table's foot.
  void _paintBetween(Canvas canvas, Offset offset) {
    final _Columns(:held, :strength, :look) = _columns;
    if (held == null || look.behind == null) return;
    final start =
            _columns.starts[held] +
            (_columns.shifts[held] ?? 0) -
            _offset.pixels,
        width = _columns.widths[held],
        left = _way == TextDirection.ltr
            ? _padding.left + start
            : size.width - _padding.right - start - width;
    final lines = [
      for (final line in _columns.whole)
        MatrixUtils.transformRect(
          line.getTransformTo(this),
          Offset.zero & line.size,
        ),
    ]..sort((a, b) => a.top.compareTo(b.top));
    var at = 0.0;
    for (final line in [...lines, Rect.fromLTWH(0, size.height, 0, 0)]) {
      final to = math.min(line.top, size.height);
      if (to > at) {
        final box = Rect.fromLTRB(left, at, left + width, to).shift(offset);
        canvas.saveLayer(box, look.paintAt(strength));
        _behind.paint(canvas, look.behind!, box, _way);
        canvas.restore();
      }
      at = math.max(at, line.bottom);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_wide <= size.width) {
      _clip.layer = null;
      _paintBetween(context.canvas, offset);
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        _paintBetween(context.canvas, offset);
        super.paint(context, offset);
      },
      oldLayer: _clip.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _wide <= size.width ? null : Offset.zero & size;

  // What is out of sight at the sides is there for a screen reader, which scrolls to it.
  @override
  Rect? describeSemanticsClip(RenderObject? child) {
    final more = math.max(0.0, _wide - size.width);
    return Rect.fromLTRB(-more, 0, size.width + more, size.height);
  }

  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) {
    final at = MatrixUtils.transformRect(
      target.getTransformTo(this),
      rect ?? target.paintBounds,
    );
    // A line is as wide as the table: it shows wherever that is scrolled to.
    if (at.width >= size.width) {
      return RevealedOffset(offset: _offset.pixels, rect: at);
    }
    final ltr = _way == TextDirection.ltr,
        start = ltr ? at.left : size.width - at.right,
        by = start - (size.width - at.width) * alignment;
    return RevealedOffset(
      offset: _offset.pixels + by,
      rect: at.translate(ltr ? -by : by, 0),
    );
  }

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (!_offset.allowImplicitScrolling) {
      return super.showOnScreen(
        descendant: descendant,
        rect: rect,
        duration: duration,
        curve: curve,
      );
    }
    super.showOnScreen(
      rect: RenderViewportBase.showInViewport(
        descendant: descendant,
        rect: rect,
        viewport: this,
        offset: _offset,
        duration: duration,
        curve: curve,
      ),
      duration: duration,
      curve: curve,
    );
  }
}

/// A line of a table in a [RawTableColumns], the headings or a row: as wide as
/// all columns together, and scrolled sideways with the other lines.
///
/// Put what a row looks like in it, such as its background and its padding, round
/// the [RawTableCells].
///
/// {@category Data display}
class RawTableLine extends StatelessWidget {
  /// The line [child].
  const RawTableLine({super.key, this.heldDecoration, required this.child});

  /// Painted behind the cell of a column that is moved, in place of
  /// [RawTableColumns.heldDecoration]: for a line of another colour, such as a
  /// chosen row.
  final Decoration? heldDecoration;

  /// The line.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Decoration>(
        'heldDecoration',
        heldDecoration,
        defaultValue: null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final table = _Scope.of(context);
    return _Line(
      columns: table._columns,
      offset: _Position.of(context),
      padding: table.widget.padding.horizontal,
      way: Directionality.of(context),
      behind: heldDecoration,
      child: RepaintBoundary(child: child),
    );
  }
}

class _Line extends SingleChildRenderObjectWidget {
  const _Line({
    required this.columns,
    required this.offset,
    required this.padding,
    required this.way,
    required this.behind,
    required Widget super.child,
  });

  final _Columns columns;
  final ViewportOffset offset;
  final double padding;
  final TextDirection way;
  final Decoration? behind;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLine(columns, offset, padding, way, behind);

  @override
  void updateRenderObject(BuildContext context, _RenderLine renderObject) =>
      renderObject
        ..offset = offset
        ..padding = padding
        ..way = way
        ..behind = behind;
}

class _RenderLine extends RenderShiftedBox {
  _RenderLine(
    this._columns,
    this._offset,
    this._padding,
    this._way,
    this.behind,
  ) : super(null);

  final _Columns _columns;

  // Read as the held cell is painted.
  Decoration? behind;

  ViewportOffset _offset;
  set offset(ViewportOffset value) {
    if (value == _offset) return;
    if (attached) {
      _offset.removeListener(_scrolled);
      value.addListener(_scrolled);
    }
    _offset = value;
    _scrolled();
  }

  double _padding;
  set padding(double value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    _scrolled();
  }

  void _scrolled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns
      ..addListener(markNeedsLayout)
      ..whole.add(this);
    _offset.addListener(_scrolled);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..whole.remove(this);
    _offset.removeListener(_scrolled);
    super.detach();
  }

  BoxConstraints _inside(BoxConstraints box) {
    final wide = math.max(box.maxWidth, _columns.total + _padding);
    return box.copyWith(minWidth: wide, maxWidth: wide);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      child!.getDryLayout(_inside(constraints)).height,
    ),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      child!.getMinIntrinsicHeight(math.max(width, _columns.total + _padding));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child!.getMaxIntrinsicHeight(math.max(width, _columns.total + _padding));

  @override
  void performLayout() {
    final child = this.child!
      ..layout(_inside(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(constraints.maxWidth, child.size.height));
  }

  // Where it is scrolled to is read as it is painted, so that no line is laid out for it.
  Offset get _at => Offset(
    _way == TextDirection.ltr
        ? -_offset.pixels
        : size.width - child!.size.width + _offset.pixels,
    0,
  );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_at.dx, 0, 0, 1);

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset + _at);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _at,
        position: position,
        hitTest: (result, at) => child!.hitTest(result, position: at),
      );
}

/// The cells of a line of a [RawTableColumns], each as wide as its column.
///
/// {@category Data display}
class RawTableCells extends StatelessWidget {
  /// Lays out [children], one for each column, in the order of
  /// [RawTableColumns.columns].
  const RawTableCells({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  /// The cells.
  final List<Widget> children;

  /// Where a cell stands that is lower than the others.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<CrossAxisAlignment>(
        'crossAxisAlignment',
        crossAxisAlignment,
        defaultValue: CrossAxisAlignment.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = _Scope.of(context)._columns;
    return ValueListenableBuilder(
      valueListenable: columns.hidden,
      builder: (context, hidden, _) => _Cells(
        columns: columns,
        way: Directionality.of(context),
        align: crossAxisAlignment,
        children: [
          for (final (i, child) in children.indexed)
            hidden.contains(i) ? const SizedBox.shrink() : child,
        ],
      ),
    );
  }
}

/// The headings of a [RawTableColumns], with an edge after each that people drag.
///
/// A double click on an edge makes the column as wide as its heading and the
/// widest of its cells that are built. A press there doesn't reach the heading.
///
/// {@category Data display}
class RawTableHeadings extends StatelessWidget {
  /// Lays out [children], one for each column, in the order of
  /// [RawTableColumns.columns].
  const RawTableHeadings({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.edgeBuilder,
    this.edgeBefore = 3,
    this.edgeAfter = 2,
    this.onChooseColumns,
  });

  /// The headings.
  final List<Widget> children;

  /// Where a heading stands that is lower than the others.
  final CrossAxisAlignment crossAxisAlignment;

  /// Draws an edge that can be dragged, with its middle at the end of the
  /// column; [WidgetState.dragged] is in the states meanwhile. A finger needs to
  /// see a grip there. Null draws nothing, which will do for a mouse: its pointer
  /// changes over the edge.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  edgeBuilder;

  /// How far the area for an edge reaches into its column, and past it: a few
  /// pixels for a mouse, and for a finger as far as the text beside it allows.
  final double edgeBefore;

  /// See [edgeBefore].
  final double edgeAfter;

  /// Opens your menu that hides and shows columns, at the heading of a column,
  /// with what [RawTableColumns.choicesOf] gives for the heading's context.
  /// Shift+F10 and the menu key ask for it on a heading that has the keyboard,
  /// and a screen reader has it as an action. Null: there is none.
  final void Function(BuildContext heading, String id)? onChooseColumns;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<CrossAxisAlignment>(
          'crossAxisAlignment',
          crossAxisAlignment,
          defaultValue: CrossAxisAlignment.center,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('edgeBuilder', edgeBuilder),
      )
      ..add(DoubleProperty('edgeBefore', edgeBefore, defaultValue: 3))
      ..add(DoubleProperty('edgeAfter', edgeAfter, defaultValue: 2))
      ..add(
        ObjectFlagProperty<void Function(BuildContext heading, String id)?>.has(
          'onChooseColumns',
          onChooseColumns,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final table = _Scope.of(context);
    return _EdgesUnder(
      children: [
        RawTableCells(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (final (i, child) in children.indexed)
              _Heading(
                table: table,
                index: i,
                onChooseColumns: onChooseColumns,
                child: child,
              ),
          ],
        ),
        if (table.widget.onLayoutChanged != null)
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: table._columns.hidden,
              builder: (context, hidden, _) => _Cells(
                columns: table._columns,
                way: Directionality.of(context),
                edges: (before: edgeBefore, after: edgeAfter),
                children: [
                  for (var i = 0; i < children.length; i++)
                    table._canSize(i) && !hidden.contains(i)
                        ? _Edge(
                            table: table,
                            index: i,
                            before: edgeBefore,
                            after: edgeAfter,
                            builder: edgeBuilder,
                          )
                        : const SizedBox.shrink(),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// The edges lie over the headings for the pointer and under them to look at, so that a heading that is moved covers them.
class _EdgesUnder extends Stack {
  const _EdgesUnder({required super.children})
    : super(fit: StackFit.passthrough, clipBehavior: Clip.none);

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderEdgesUnder(
    textDirection: Directionality.of(context),
    fit: fit,
    clipBehavior: clipBehavior,
  );
}

class _RenderEdgesUnder extends RenderStack {
  _RenderEdgesUnder({super.textDirection, super.fit, super.clipBehavior});

  @override
  void paintStack(PaintingContext context, Offset offset) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      context.paintChild(
        child,
        offset + (child.parentData! as StackParentData).offset,
      );
    }
  }
}

class _Heading extends StatefulWidget {
  const _Heading({
    required this.table,
    required this.index,
    required this.onChooseColumns,
    required this.child,
  });

  final _RawTableColumnsState table;
  final int index;
  final void Function(BuildContext heading, String id)? onChooseColumns;
  final Widget child;

  @override
  State<_Heading> createState() => _HeadingState();
}

class _HeadingState extends State<_Heading> {
  final _node = FocusNode(
    debugLabel: 'RawTableHeadings',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // Behind an open menu too.
  bool get hasKeyboard =>
      _node.enclosingScope?.focusedChild?.ancestors.contains(_node) ?? false;

  bool takeKeyboard() {
    final to = _node.traversalDescendants.firstOrNull;
    to?.requestFocus();
    return to != null;
  }

  @override
  void initState() {
    super.initState();
    widget.table._headings.add(this);
  }

  @override
  void didUpdateWidget(_Heading old) {
    super.didUpdateWidget(old);
    old.table._headings.remove(this);
    widget.table._headings.add(this);
  }

  @override
  void dispose() {
    widget.table._headings.remove(this);
    _node.dispose();
    super.dispose();
  }

  void _choose() {
    final _Heading(:table, :index) = widget;
    widget.onChooseColumns!(context, table._columns.columns[index].id);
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
    final _Heading(:table, :index, :child) = widget;
    if (table.widget.onLayoutChanged == null) return child;
    return Focus(
      focusNode: _node,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(event),
      child: RawDragEscape(
        value: null,
        onEscape: (_) => table._putBack(),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {if (table._canMove(index)) ..._gestures()},
          child: ValueListenableBuilder(
            valueListenable: table._columns.orders,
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
  }

  Map<CustomSemanticsAction, VoidCallback> _actions(BuildContext context) {
    final _Heading(:table, :index) = widget;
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
      if (table._canSize(index)) ...{
        CustomSemanticsAction(label: size.tableColumnWiderLabel): () =>
            table._widen(index, 10),
        CustomSemanticsAction(label: size.tableColumnNarrowerLabel): () =>
            table._widen(index, -10),
      },
      if (table._canHide(index))
        CustomSemanticsAction(label: size.tableColumnHideLabel): () =>
            table._show([index], on: false),
      if (widget.onChooseColumns != null)
        CustomSemanticsAction(label: size.tableColumnsChooseLabel): _choose,
    };
  }

  Map<Type, GestureRecognizerFactory> _gestures() {
    final _Heading(:table, :index) = widget;
    final hold = table.widget.moveAfterHold;
    const mouse = {PointerDeviceKind.mouse};
    return {
      if (!hold)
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
      LongPressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            LongPressGestureRecognizer.new,
            (press) => press
              ..supportedDevices = hold
                  ? null
                  : PointerDeviceKind.values.toSet().difference(mouse)
              ..onLongPressStart = ((start) =>
                  table._lift(index, start.globalPosition.dx))
              ..onLongPressMoveUpdate = ((move) =>
                  table._drag(move.globalPosition.dx))
              ..onLongPressEnd = ((_) => table._letGo())
              ..onLongPressCancel = table._letGo,
          ),
    };
  }
}

class _Edge extends StatelessWidget {
  const _Edge({
    required this.table,
    required this.index,
    required this.before,
    required this.after,
    this.builder,
  });

  final _RawTableColumnsState table;
  final int index;
  final double before, after;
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
              valueListenable: table._dragging,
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

  final _RawTableColumnsState table;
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

  final _RawTableColumnsState table;
  int index;

  @override
  MouseCursor get cursor => table._cursor(index);
}

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.columns,
    required this.way,
    this.align = CrossAxisAlignment.center,
    this.edges,
    required super.children,
  });

  final _Columns columns;
  final TextDirection way;
  final CrossAxisAlignment align;

  /// With it the children are what lies over the end of each column.
  final ({double before, double after})? edges;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCells(columns, way, align, edges);

  @override
  void updateRenderObject(BuildContext context, _RenderCells renderObject) =>
      renderObject
        ..way = way
        ..align = align
        ..edges = edges;
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  _RenderCells(this._columns, this._way, this._align, this._edges);

  final _Columns _columns;

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  CrossAxisAlignment _align;
  set align(CrossAxisAlignment value) {
    if (value == _align) return;
    _align = value;
    markNeedsLayout();
  }

  ({double before, double after})? _edges;
  set edges(({double before, double after})? value) {
    if (value == _edges) return;
    _edges = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsPaint);
    if (_edges == null) _columns.lines.add(this);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..moves.removeListener(markNeedsPaint)
      ..lines.remove(this);
    super.detach();
  }

  // How wide the cell [i] would like to be.
  double _wants(int i) {
    var n = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (n++ == i) return child.getMaxIntrinsicWidth(double.infinity);
    }
    return 0;
  }

  BoxConstraints _cell(int i, BoxConstraints box) {
    final width = _columns.widths[i];
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: _align == CrossAxisAlignment.stretch && box.hasBoundedHeight
          ? box.maxHeight
          : 0,
      maxHeight: box.maxHeight,
    );
  }

  double _tallest(double Function(int i, RenderBox child) of) {
    var most = 0.0, i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      most = math.max(most, of(i++, child));
    }
    return most;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _columns.total;

  @override
  double computeMaxIntrinsicWidth(double height) => _columns.total;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest((i, child) => child.getMinIntrinsicHeight(_columns.widths[i]));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest((i, child) => child.getMaxIntrinsicHeight(_columns.widths[i]));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  Size _size(BoxConstraints box, double height) => box.constrain(
    Size(box.hasBoundedWidth ? box.maxWidth : _columns.total, height),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _edges != null
      ? constraints.biggest
      : _size(
          constraints,
          _tallest(
            (i, child) => child.getDryLayout(_cell(i, constraints)).height,
          ),
        );

  @override
  void performLayout() {
    assert(
      childCount == _columns.columns.length,
      'A line has a cell for each column: ${_columns.columns.length}, not '
      '$childCount.',
    );
    final edges = _edges;
    if (edges != null) {
      size = constraints.biggest;
      var i = 0;
      for (var child = firstChild; child != null; child = childAfter(child)) {
        final reach = edges.before + edges.after;
        child.layout(BoxConstraints.tight(Size(reach, size.height)));
        _put(
          child,
          _columns.starts[i] + _columns.widths[i] - edges.before,
          reach,
          0,
        );
        i++;
      }
      return;
    }
    size = _size(
      constraints,
      _tallest((i, child) {
        child.layout(_cell(i, constraints), parentUsesSize: true);
        return child.size.height;
      }),
    );
    var i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final free = size.height - child.size.height;
      _put(child, _columns.starts[i], _columns.widths[i], switch (_align) {
        CrossAxisAlignment.start => 0,
        CrossAxisAlignment.end => free,
        _ => free / 2,
      });
      i++;
    }
  }

  void _put(RenderBox child, double start, double width, double top) =>
      (child.parentData! as _CellData).offset = Offset(
        _way == TextDirection.ltr ? start : size.width - start - width,
        top,
      );

  // A screen reader hears the cells as they show.
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final cells = getChildrenAsList();
    for (final i in _columns.order) {
      if (i < cells.length) visitor(cells[i]);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  Offset _at(int i, RenderBox child) {
    final by = _columns.shifts[i] ?? 0;
    return (child.parentData! as _CellData).offset +
        Offset(_way == TextDirection.ltr ? by : -by, 0);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    var i = 0;
    for (var one = firstChild; one != child; one = childAfter(one!)) {
      i++;
    }
    final at = _at(i, child);
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    var i = 0;
    RenderBox? held;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (i == _columns.held) {
        held = child;
      } else {
        context.paintChild(child, offset + _at(i, child));
      }
      i++;
    }
    // The edge of a column that is moved is under it.
    if (held != null && _edges == null) _paintHeld(context, offset, held);
  }

  late final _behind = _Behind(markNeedsPaint);

  @override
  void dispose() {
    _behind.dispose();
    super.dispose();
  }

  // The held cell over the others, with what is behind it as high as the line.
  void _paintHeld(PaintingContext context, Offset offset, RenderBox child) {
    final _Columns(:held!, :strength, :look) = _columns;
    RenderObject? up = parent;
    while (up != null && up is! _RenderLine) {
      up = up.parent;
    }
    final line = up as _RenderLine?,
        whole = line == null
            ? Offset.zero & size
            : MatrixUtils.transformRect(
                Matrix4.inverted(getTransformTo(line)),
                Offset.zero & line.size,
              ),
        at = offset + _at(held, child) + look.offset * strength;
    final box = Rect.fromLTWH(
      at.dx,
      offset.dy + whole.top,
      child.size.width,
      whole.height,
    );
    void draw(PaintingContext context, Offset _) {
      if (line?.behind ?? look.behind case final behind?) {
        _behind.paint(context.canvas, behind, box, _way);
      }
      context.paintChild(child, at);
    }

    final paint = look.paintAt(strength), alpha = (255 * paint.color.a).round();
    if (alpha == 255) return draw(context, offset);
    if (child.needsCompositing) {
      context.pushOpacity(offset, alpha, draw);
      return;
    }
    context.canvas.saveLayer(
      box.expandToInclude(at & child.size).inflate(box.height),
      paint,
    );
    draw(context, offset);
    context.canvas.restore();
  }
}
