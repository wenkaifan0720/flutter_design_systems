import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'rows.dart';
import 'triangle.dart';
import 'window_scope.dart';

/// Which items of a tree are open and which are chosen.
///
/// {@category Lists}
typedef MacOs9TreeController<T extends Object> = RawTreeController<T>;

/// A column of a [MacOs9Table].
///
/// {@category Lists}
@immutable
class MacOs9TableColumn<T> {
  /// A column named [label] with the text of [textOf].
  const MacOs9TableColumn({
    required this.label,
    required this.textOf,
    this.width = 100,
    this.numeric = false,
  });

  /// The name at its top.
  final String label;

  /// The text of a row in this column.
  final String Function(T row) textOf;

  /// The width at first, in pixels; larger text makes it as much wider. The user
  /// can drag the edge of its name.
  final int width;

  /// Whether it has numbers, which stand at the end of the column.
  final bool numeric;
}

/// A list with columns, such as the files of a folder with their dates.
///
/// The rows are chosen as in a [MacOs9ListBox]; a chosen one has its name in a
/// dark box. The column that the rows are sorted by is darker, with a button
/// at the end of the head that turns the order round. Give the table a height;
/// otherwise it is as high as its rows.
///
/// ```dart
/// MacOs9Table<File>(
///   columns: [
///     MacOs9TableColumn(label: 'Name', textOf: (file) => file.name, width: 160),
///     MacOs9TableColumn(label: 'Size', textOf: (file) => file.size, numeric: true),
///   ],
///   rows: files,
///   selected: chosen,
///   onSelected: (files) => setState(() => chosen = files),
///   onActivate: open,
/// )
/// ```
///
/// {@category Lists}
class MacOs9Table<T extends Object> extends StatefulWidget {
  /// A table of [rows].
  const MacOs9Table({
    super.key,
    required this.columns,
    required List<T> this.rows,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.onActivate,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.iconOf,
    this.isChecked,
    this.onChecked,
    this.hasFrame = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : controller = null;

  /// A table of a tree, whose rows open with the triangle before them. The
  /// [controller] has what is chosen and whether it can be several.
  const MacOs9Table.tree({
    super.key,
    required this.columns,
    required MacOs9TreeController<T> this.controller,
    this.onSelected,
    this.onActivate,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.iconOf,
    this.isChecked,
    this.onChecked,
    this.hasFrame = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : rows = null,
       selected = const {},
       multiple = false;

  /// The columns, from the start to the end.
  final List<MacOs9TableColumn<T>> columns;

  /// The rows, from top to bottom; null in a tree.
  final List<T>? rows;

  /// The tree; null in a table without one.
  final MacOs9TreeController<T>? controller;

  /// The chosen rows, outside a tree.
  final Set<T> selected;

  /// Called with the chosen rows; null when none can be chosen, except in a
  /// tree.
  final ValueChanged<Set<T>>? onSelected;

  /// Whether several can be chosen, with Shift or Command and a click; outside a
  /// Mac it is Ctrl.
  final bool multiple;

  /// Called for a row with a double click or Enter. In a tree that opens and
  /// closes what has children.
  final ValueChanged<T>? onActivate;

  /// The index of the column that the rows are sorted by; null for none.
  final int? sortColumnIndex;

  /// Whether they go up in that column.
  final bool sortAscending;

  /// Called to sort the rows by another column or the other way round; null when
  /// the head can't be pressed.
  final void Function(int column, bool ascending)? onSort;

  /// An icon before the first text of a row, 16 pixels wide and high; null for
  /// none. It is darker while the row is chosen.
  final Widget? Function(T row)? iconOf;

  /// Whether the checkbox at the start of a row is checked; null when the rows
  /// have none.
  final bool Function(T row)? isChecked;

  /// Called with the new value of a row's checkbox, by a press on it or Space.
  final void Function(T row, bool checked)? onChecked;

  /// Whether there is a line round it. Without one it fills a [MacOs9Window],
  /// whose own line it shares.
  final bool hasFrame;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.tableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOs9Style? style;

  @override
  State<MacOs9Table<T>> createState() => _MacOs9TableState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('columns', columns.map((c) => c.label)))
      ..add(IntProperty('rows', rows?.length, defaultValue: null))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(IntProperty('sortColumnIndex', sortColumnIndex, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9TableState<T extends Object> extends State<MacOs9Table<T>> {
  // The width of each column, in pixels, for text of the usual size.
  late List<int> _widths = _given;
  // The column whose edge is dragged, and how wide it was.
  int? _dragged;
  int _from = 0;
  double _start = 0;

  List<int> get _given => [for (final column in widget.columns) column.width];

  @override
  void didUpdateWidget(MacOs9Table<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals([for (final column in old.columns) column.width], _given)) {
      _widths = _given;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [widget.style, theme.tableStyle];
    final words = macOs9ListText(context, layers);
    final times = macOs9TimesOf(context, words);
    // The head is a pixel higher than a row, with its last line.
    final headHeight =
        macOs9RowHeight(context, macOs9LineOf(context, words) + 7) + 1;
    MacOs9ListView<T> list() => MacOs9ListView<T>(
      columns: widget.columns,
      widths: [for (final width in _widths) width * times],
      rows: widget.rows ?? const [],
      controller: widget.controller,
      selected: widget.selected,
      onSelected: widget.onSelected,
      multiple: widget.multiple,
      onActivate: widget.onActivate,
      sortColumnIndex: widget.sortColumnIndex,
      iconOf: widget.iconOf,
      isChecked: widget.isChecked,
      onChecked: widget.onChecked,
      hasFrame: widget.hasFrame,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel,
      layers: layers,
      headHeight: headHeight,
      head: _head(context, words, headHeight, times),
      corner: _corner(context),
    );
    final tree = widget.controller;
    return tree == null
        ? list()
        : ListenableBuilder(listenable: tree, builder: (_, _) => list());
  }

  Widget _head(BuildContext context, TextStyle words, int height, int times) {
    final grid = MacOs9Grid.of(context);
    final c = MacOs9Theme.of(context).colors;
    final line = macOs9LineOf(context, words);
    final touched = MacOs9Theme.isTouched(context);
    final sort = widget.onSort;
    final isActive = MacOs9WindowScope.isActiveOf(context);
    Widget piece(int i, Set<WidgetState> states) {
      final column = widget.columns[i];
      final sorted = widget.sortColumnIndex == i;
      final label = macOs9Padding(
        context,
        macOs9Label(
          Text(column.label),
          style: words,
          color: isActive ? c.text : c.disabledText,
          alignment: macOs9ColumnAlignment(column),
        ),
        start: i > 0
            ? 7
            : 2 +
                  macOs9NameStart(
                    context,
                    times,
                    tree: widget.controller != null,
                    box: widget.isChecked != null,
                    icon: widget.iconOf != null,
                  ),
        top: (height - line) ~/ 2,
        end: touched && sorted ? 20 : 6,
      );
      return MacOs9Paint(
        painter: (canvas) {
          _piece(
            canvas,
            c,
            dark: sorted || states.contains(WidgetState.pressed),
            isActive: isActive,
          );
          // The line under a dark piece ends in the next one.
          if (i > 0 && widget.sortColumnIndex == i - 1 && isActive) {
            canvas.rect(0, canvas.height - 1, 1, 1, c.shades[5]);
          }
          if (touched && sorted) {
            _sign(canvas, c, canvas.width - 15, (canvas.height - 8) ~/ 2);
          }
        },
        child: SizedBox.expand(child: label),
      );
    }

    return MacOs9Paint(
      // What is over the rest of the rows.
      painter: (canvas) {
        final from = _widths.fold(0, (sum, width) => sum + width) * times;
        if (from < canvas.width) {
          _piece(canvas, c, from: from, isActive: isActive);
        }
      },
      child: ClipRect(
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, _) in widget.columns.indexed)
                  SizedBox(
                    width: grid.size(_widths[i] * times),
                    child: sort == null
                        ? piece(i, const {})
                        : ExcludeFocus(
                            child: RawButton(
                              // With a mouse the button at the end turns the
                              // order round.
                              onPressed: () => widget.sortColumnIndex != i
                                  ? sort(i, true)
                                  : touched
                                  ? sort(i, !widget.sortAscending)
                                  : null,
                              semanticSelected: widget.sortColumnIndex == i,
                              mouseCursor: SystemMouseCursors.basic,
                              builder: (context, states, _) => piece(i, states),
                            ),
                          ),
                  ),
              ],
            ),
            for (final (i, _) in widget.columns.indexed)
              _edgeOf(i, height, times),
          ],
        ),
      ),
    );
  }

  // Draws a piece of the head with its last line. What begins at [from] goes on
  // beyond the end.
  static void _piece(
    MacOs9Canvas canvas,
    MacOs9Colors c, {
    bool dark = false,
    bool isActive = true,
    int? from,
  }) {
    final s = c.shades;
    final x = from ?? 0;
    final w = from == null ? canvas.width : canvas.width - from + 1;
    final h = canvas.height - 1;
    if (!isActive) {
      canvas
        ..rect(x, 0, w, h + 1, s[dark ? 7 : 10])
        ..rect(x + 1, 1, w - 1, h - 1, s[dark ? 11 : 13])
        ..rect(x, h, 1, 1, s[dark ? 8 : 10])
        ..rect(x + 1, h, w - 1, 1, s[9]);
      if (dark) {
        canvas
          ..rect(w - 1, 0, 1, 1, s[8])
          ..rect(w - 1, 1, 1, h - 1, s[9]);
      }
      return;
    }
    if (dark) {
      canvas
        ..rect(0, 0, w, h, s[8])
        ..rect(0, 0, w - 1, 1, s[1])
        ..rect(w - 1, 0, 1, 1, s[2])
        ..rect(0, 1, 1, h - 1, s[1])
        ..rect(1, 1, w - 3, 1, s[5])
        ..rect(w - 2, 1, 1, 1, s[7])
        ..rect(1, 2, 1, h - 3, s[5])
        ..rect(1, h - 1, 1, 1, s[7])
        ..rect(2, h - 1, w - 3, 1, s[10])
        ..rect(w - 2, 2, 1, h - 3, s[10])
        ..rect(w - 1, 1, 1, h - 1, s[4])
        ..rect(0, h, 1, 1, s[2])
        ..rect(1, h, w - 1, 1, s[4]);
      return;
    }
    canvas
      ..rect(x, 0, w, h, s[12])
      ..rect(x, 0, w, 1, s[6])
      ..rect(x, 1, 1, h - 1, s[6])
      ..rect(x + 1, 1, w - 2, 1, s[15])
      ..rect(x + 1, 2, 1, h - 3, s[15])
      ..rect(x + 2, h - 1, w - 2, 1, s[8])
      ..rect(x + w - 1, 2, 1, h - 2, s[8])
      ..rect(x, h, w, 1, s[3]);
  }

  static final MacOs9Picture _up = MacOs9Picture(const [
    '...45...',
    '...bb...',
    '..4220..',
    '..bbbb..',
    '.421110.',
    '.bbbbbb.',
    '42111110',
  ]);

  static final MacOs9Picture _down = MacOs9Picture(const [
    '42111110',
    '.bbbbbb.',
    '.421110.',
    '..bbbb..',
    '..4220..',
    '...bb...',
    '...45...',
  ]);

  void _sign(MacOs9Canvas canvas, MacOs9Colors c, int x, int y) => canvas
      .picture(widget.sortAscending ? _up : _down, x, y, c, directional: true);

  // Beside the head: turns the order round.
  Widget _corner(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final sort = widget.onSort, sorted = widget.sortColumnIndex;
    Widget face(Set<WidgetState> states) => MacOs9Paint(
      painter: (canvas) {
        _piece(
          canvas,
          c,
          dark: states.contains(WidgetState.pressed),
          isActive: MacOs9WindowScope.isActiveOf(context),
        );
        if (sorted != null) _sign(canvas, c, 4, (canvas.height - 8) ~/ 2);
      },
      child: const SizedBox.expand(),
    );
    return sort == null || sorted == null
        ? face(const {})
        : ExcludeSemantics(
            child: ExcludeFocus(
              child: RawButton(
                onPressed: () => sort(sorted, !widget.sortAscending),
                mouseCursor: SystemMouseCursors.basic,
                builder: (context, states, _) => face(states),
              ),
            ),
          );
  }

  // The edge of column [i], which can be dragged.
  Widget _edgeOf(int i, int height, int times) {
    final grid = MacOs9Grid.of(context);
    final end =
        _widths.take(i + 1).fold(0, (sum, width) => sum + width) * times;
    final reach = MacOs9Theme.isTouched(context) ? 10 : 4;
    return PositionedDirectional(
      start: grid.size(end - reach),
      top: 0,
      width: grid.size(reach * 2),
      height: grid.size(height),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          dragStartBehavior: DragStartBehavior.down,
          onHorizontalDragStart: (drag) {
            _dragged = i;
            _from = _widths[i];
            _start = drag.globalPosition.dx;
          },
          onHorizontalDragUpdate: (drag) {
            if (_dragged != i) return;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final by = (grid.round(drag.globalPosition.dx - _start) / times)
                .round();
            setState(() {
              _widths = [..._widths];
              _widths[i] = math.max(24, _from + (rtl ? -by : by));
            });
          },
          onHorizontalDragEnd: (_) => _dragged = null,
          onHorizontalDragCancel: () => _dragged = null,
        ),
      ),
    );
  }
}

/// The text of a table and a tree.
TextStyle macOs9ListText(BuildContext context, List<MacOs9Style?> layers) =>
    MacOs9StyleOf(
      layers,
      const {},
    ).text(MacOs9Theme.of(context).textTheme.list);

/// Where the text of [column] stands in it.
AlignmentGeometry macOs9ColumnAlignment(MacOs9TableColumn<Object?> column) =>
    column.numeric
    ? AlignmentDirectional.topEnd
    : AlignmentDirectional.topStart;

/// Where the box round the first words of a row begins, in pixels: after the
/// triangle of a [tree], a checkbox and an [icon].
int macOs9NameStart(
  BuildContext context,
  int times, {
  int depth = 0,
  required bool tree,
  required bool box,
  required bool icon,
}) =>
    _edge(context) +
    times *
        (_indent * depth +
            (tree ? 20 : 5) +
            (box ? macOs9BoxSizeOf(context) + (icon ? 9 : 4) : 0) +
            (icon ? 21 : 0));

// How much further in the rows are with a finger.
int _edge(BuildContext context) => MacOs9Theme.isTouched(context) ? 6 : 0;

// How much further in a row is than the one it belongs to.
const int _indent = 16;

/// The rows of a table or a tree, with the first column's triangles, checkboxes
/// and icons.
class MacOs9ListView<T extends Object> extends StatelessWidget {
  /// The rows of [controller], or [rows] without one.
  const MacOs9ListView({
    super.key,
    required this.columns,
    required this.widths,
    required this.rows,
    required this.controller,
    required this.selected,
    required this.onSelected,
    required this.multiple,
    required this.onActivate,
    this.sortColumnIndex,
    required this.iconOf,
    required this.isChecked,
    required this.onChecked,
    this.hasFrame = true,
    required this.autofocus,
    required this.semanticLabel,
    required this.layers,
    this.head,
    this.headHeight = 0,
    this.corner,
  });

  /// As in [MacOs9Table].
  final List<MacOs9TableColumn<T>> columns;

  /// The widths of the columns, in pixels.
  final List<int> widths;

  /// As in [MacOs9Table].
  final List<T> rows;

  /// As in [MacOs9Table].
  final MacOs9TreeController<T>? controller;

  /// As in [MacOs9Table].
  final Set<T> selected;

  /// As in [MacOs9Table].
  final ValueChanged<Set<T>>? onSelected;

  /// As in [MacOs9Table].
  final bool multiple;

  /// As in [MacOs9Table].
  final ValueChanged<T>? onActivate;

  /// As in [MacOs9Table].
  final int? sortColumnIndex;

  /// As in [MacOs9Table].
  final Widget? Function(T row)? iconOf;

  /// As in [MacOs9Table].
  final bool Function(T row)? isChecked;

  /// As in [MacOs9Table].
  final void Function(T row, bool checked)? onChecked;

  /// As in [MacOs9Table].
  final bool hasFrame;

  /// As in [MacOs9Table].
  final bool autofocus;

  /// As in [MacOs9Table].
  final String? semanticLabel;

  /// The styles, the first before the others.
  final List<MacOs9Style?> layers;

  /// As in [MacOs9Rows].
  final Widget? head;

  /// As in [MacOs9Rows].
  final int headHeight;

  /// As in [MacOs9Rows].
  final Widget? corner;

  void _select(Set<T> next) {
    final tree = controller;
    if (tree != null) {
      final changed = tree.multiSelectionEnabled
          ? {
              ...tree.selected.difference(next),
              ...next.difference(tree.selected),
            }
          : next.difference(tree.selected);
      changed.forEach(tree.select);
      if (changed.isEmpty) return;
    }
    onSelected?.call(next);
  }

  // The arrow to the end opens an item and goes in, the one to the start closes
  // it and goes out.
  KeyEventResult _key(
    BuildContext context,
    KeyEvent event,
    ValueChanged<T> go,
  ) {
    final chosen = controller?.selected ?? selected;
    final key = event.logicalKey;
    if (isChecked != null && key == LogicalKeyboardKey.space) {
      if (chosen.isEmpty) return KeyEventResult.ignored;
      if (event is KeyDownEvent) chosen.forEach(_check);
      return KeyEventResult.handled;
    }
    final tree = controller, node = chosen.firstOrNull;
    if (tree == null || node == null) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (inward, outward) = rtl
        ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
        : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
    final open = tree.isExpanded(node);
    if (key == inward) {
      if (!tree.hasChildren(node)) return KeyEventResult.handled;
      open ? go(tree.childrenOf(node).first) : tree.expand(node);
    } else if (key == outward && open) {
      tree.collapse(node);
    } else if (key == outward) {
      final parent = tree.rows
          .where((row) => row.node == node)
          .firstOrNull
          ?.parent;
      if (parent != null) go(parent);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _check(T row) => onChecked?.call(row, !isChecked!(row));

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final words = macOs9ListText(context, layers);
    final times = macOs9TimesOf(context, words);
    final line = macOs9LineOf(context, words);
    final height = macOs9RowHeight(context, line + 6);
    final base = MacOs9StyleOf(layers, const {});
    final touched = MacOs9Theme.isTouched(context);
    final size = macOs9BoxSizeOf(context);
    final tree = controller;
    final nodes = tree?.rows;
    final depths = nodes == null
        ? const <Object, RawTreeRow<Never>>{}
        : {for (final row in nodes) row.node: row};
    int depthOf(T row) => depths[row]?.depth ?? 0;
    // The start of the triangle and of the checkbox, in pixels.
    int triangleOf(T row) =>
        _edge(context) + times * (_indent * depthOf(row) + 8);
    int boxOf(T row) =>
        _edge(context) +
        times * (_indent * depthOf(row) + (tree == null ? 5 : 20));
    // Whether [at] is on a mark that begins at [x].
    bool isOn(double at, int x, int size) =>
        at >= x - (touched ? 14 : 3) && at < x + size + (touched ? 14 : 2);
    final translated = RawWidgetsLocalizations.of(context);

    return MacOs9Rows<T>(
      autofocus: autofocus,
      values: nodes == null ? rows : [for (final row in nodes) row.node],
      selected: tree?.selected ?? selected,
      onSelected: tree == null && onSelected == null ? null : _select,
      multiple: tree?.multiSelectionEnabled ?? multiple,
      labelOf: columns.first.textOf,
      onActivate: (row) => tree != null && tree.hasChildren(row)
          ? tree.toggle(row)
          : onActivate?.call(row),
      rowHeight: height,
      width: widths.fold(0, (sum, width) => sum + width),
      head: head,
      headHeight: headHeight,
      corner: corner,
      hasFrame: hasFrame,
      mouseCursor: macOs9Cursor(layers),
      semanticLabel: semanticLabel,
      mergeSemantics: isChecked == null,
      expandedOf: tree == null
          ? null
          : (row) => tree.hasChildren(row) ? tree.isExpanded(row) : null,
      hintOf: tree == null
          ? null
          : (row) => switch (depths[row]) {
              final row? => translated.treeLevelHint(
                row.depth + 1,
                row.position + 1,
                row.siblingCount,
              ),
              null => null,
            },
      onKey: (event, go) => _key(context, event, go),
      onPressedAt: (row, at) {
        final x = at == null ? null : at / grid.unit;
        if (tree != null && tree.hasChildren(row)) {
          // A screen reader has only the one press for both.
          if (x == null) tree.toggle(row);
          if (x != null && isOn(x, triangleOf(row), 7 * times)) {
            tree.toggle(row);
            return true;
          }
        }
        if (isChecked == null || x == null) return false;
        if (!isOn(x, boxOf(row), size * times)) return false;
        _check(row);
        return true;
      },
      ground: (canvas) {
        final s = c.shades;
        canvas.rect(
          0,
          0,
          canvas.width,
          canvas.height,
          base.backgroundColor ?? c.list,
        );
        final sorted = sortColumnIndex;
        if (sorted == null) return;
        canvas.rect(
          widths.take(sorted).fold(0, (sum, width) => sum + width),
          0,
          widths[sorted],
          canvas.height,
          s[c.isDark ? 9 : 13],
        );
      },
      rowBuilder: (context, index, {required chosen}) {
        final row = nodes?[index].node ?? rows[index];
        final look = MacOs9StyleOf(layers, {if (chosen) WidgetState.selected});
        final above = (height - line) ~/ 2 - 1;
        final checked = isChecked?.call(row);
        final name = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: grid.size(
                macOs9NameStart(
                  context,
                  times,
                  depth: depthOf(row),
                  tree: tree != null,
                  box: checked != null,
                  icon: iconOf != null,
                ),
              ),
              child: iconOf == null
                  ? null
                  : Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: macOs9Padding(
                        context,
                        SizedBox.square(
                          dimension: grid.size(16 * times),
                          child: _icon(row, chosen: chosen),
                        ),
                        top: (height - 1 - 16 * times) ~/ 2,
                        end: 5 * times,
                      ),
                    ),
            ),
            Flexible(
              child: macOs9Padding(
                context,
                MacOs9Paint(
                  painter: (canvas) {
                    if (!chosen) return;
                    canvas.rect(
                      0,
                      0,
                      canvas.width,
                      canvas.height,
                      look.backgroundColor ?? c.fieldText,
                    );
                  },
                  child: macOs9Padding(
                    context,
                    macOs9Label(
                      Text(columns.first.textOf(row)),
                      style: words,
                      color:
                          look.foregroundColor ??
                          (chosen ? c.field : c.fieldText),
                    ),
                    start: 1,
                    end: 2,
                  ),
                ),
                top: above,
                end: 4,
              ),
            ),
          ],
        );
        final cells = MacOs9Paint(
          painter: (canvas) {
            canvas.rect(
              0,
              canvas.height - 1,
              canvas.width,
              1,
              c.shades[c.isDark ? 10 : 15],
            );
            if (tree == null || !tree.hasChildren(row)) return;
            final open = tree.isExpanded(row);
            canvas.picture(
              open ? macOs9OpenTriangle : macOs9ClosedTriangle,
              triangleOf(row) - (open ? 2 * times : 0),
              (height - 1 - 12 * times) ~/ 2 + (open ? 3 * times : 0),
              c,
              times: times,
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, column) in columns.indexed)
                SizedBox(
                  width: grid.size(widths[i]),
                  child: i == 0
                      ? name
                      : macOs9Padding(
                          context,
                          macOs9Label(
                            Text(column.textOf(row)),
                            style: words,
                            color: base.foregroundColor ?? c.fieldText,
                            alignment: macOs9ColumnAlignment(column),
                          ),
                          start: 6,
                          top: above,
                          end: 6,
                        ),
                ),
            ],
          ),
        );
        if (checked == null) return cells;
        final x = boxOf(row);
        return Stack(
          fit: StackFit.expand,
          children: [
            cells,
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: grid.size(x + (size + 2) * times),
              child: Semantics(
                container: true,
                label: columns.first.textOf(row),
                checked: checked,
                enabled: onChecked != null,
                onTap: onChecked == null ? null : () => _check(row),
                child: MacOs9GridScope(
                  grid: times == 1 ? grid : grid.enlarged(times),
                  child: MacOs9Paint(
                    painter: (canvas) => macOs9CheckboxFace(
                      canvas,
                      canvas.width - size - 2,
                      (canvas.height - size) ~/ 2,
                      c,
                      macOs9Shown(context, {
                        if (onChecked == null) WidgetState.disabled,
                      }),
                      size: size,
                      checked: checked,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget? _icon(T row, {required bool chosen}) {
    final icon = iconOf!(row);
    return !chosen || icon == null
        ? icon
        : ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0xFF808080),
              BlendMode.modulate,
            ),
            child: icon,
          );
  }
}
