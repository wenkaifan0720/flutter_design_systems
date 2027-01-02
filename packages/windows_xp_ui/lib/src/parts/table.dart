import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'rows.dart';

/// A column of a [WinXpTable].
///
/// {@category Lists}
@immutable
class WinXpTableColumn<T> {
  /// A column named [label] with the text of [textOf].
  const WinXpTableColumn({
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

/// A list with columns, such as the files of a folder with their sizes.
///
/// The rows are chosen as in a [WinXpListBox]. The column that they are sorted
/// by has a triangle beside its name and a grey ground. Give the table a height.
///
/// ```dart
/// WinXpTable<File>(
///   columns: [
///     WinXpTableColumn(label: 'Name', textOf: (file) => file.name, width: 120),
///     WinXpTableColumn(label: 'Size', textOf: (file) => file.size, numeric: true),
///   ],
///   rows: files,
///   selected: chosen,
///   onSelected: (files) => setState(() => chosen = files),
///   sortColumnIndex: column,
///   sortAscending: ascending,
///   onSort: sort,
///   onActivate: open,
/// )
/// ```
///
/// {@category Lists}
class WinXpTable<T extends Object> extends StatefulWidget {
  /// A table of [rows].
  const WinXpTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.fullRowSelect = false,
    this.onActivate,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.iconOf,
    this.isBold,
    this.isChecked,
    this.onChecked,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns, from the start to the end.
  final List<WinXpTableColumn<T>> columns;

  /// The rows, from top to bottom.
  final List<T> rows;

  /// The chosen rows.
  final Set<T> selected;

  /// Called with the chosen rows; null when none can be chosen.
  final ValueChanged<Set<T>>? onSelected;

  /// Whether several can be chosen, with Ctrl or Shift and a click. On a Mac it
  /// is Cmd.
  final bool multiple;

  /// Whether a chosen row is coloured from end to end, and not only in the first
  /// column.
  final bool fullRowSelect;

  /// Called for a row with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// The index of the column that the rows are sorted by; null for none.
  final int? sortColumnIndex;

  /// Whether the smallest value is at the top.
  final bool sortAscending;

  /// Called to sort [rows] by another column or the other way round, when the name
  /// of a column is pressed; null when the names can't be pressed.
  final void Function(int column, bool ascending)? onSort;

  /// An icon before the first text of a row, 16 pixels wide and high; null for
  /// none.
  final Widget? Function(T row)? iconOf;

  /// Whether a row has bold letters, such as the one in work; null for none.
  final bool Function(T row)? isBold;

  /// Whether the checkbox at the start of a row is checked; null when the rows
  /// have none.
  final bool Function(T row)? isChecked;

  /// Called with the new value of a row's checkbox, by a press on it or Space.
  final void Function(T row, bool checked)? onChecked;

  /// Whether it takes the focus when it first appears, on the chosen row: there it
  /// shows what is chosen.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.tableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final WinXpStyle? style;

  @override
  State<WinXpTable<T>> createState() => _WinXpTableState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('columns', columns.map((c) => c.label)))
      ..add(IntProperty('rows', rows.length))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(IntProperty('sortColumnIndex', sortColumnIndex, defaultValue: null))
      ..add(
        FlagProperty('sortAscending', value: sortAscending, ifFalse: 'down'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

class _WinXpTableState<T extends Object> extends State<WinXpTable<T>> {
  // The width of each column, in pixels, for text of the usual size.
  late List<int> _widths = _given;
  // The column whose edge is dragged, and how wide it was.
  int? _dragged;
  int _from = 0;
  double _start = 0;

  List<int> get _given => [for (final column in widget.columns) column.width];

  @override
  void didUpdateWidget(WinXpTable<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals([for (final column in old.columns) column.width], _given)) {
      _widths = _given;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final layers = [widget.style, theme.tableStyle];
    final base = WinXpStyleOf(layers, const {});
    final words = base.text(theme.textTheme.body);
    final line = winXpLineOf(context, words);
    final height = winXpRowHeight(
      context,
      // A list without pictures is denser.
      line + (widget.iconOf == null && widget.isChecked == null ? 1 : 4),
    );
    final times = winXpTimesOf(context, words);
    final touch = WinXpTheme.isTouched(context);
    final box = 13 * times;
    final boxRoom = touch ? 32 : _boxRoom;
    final checked = widget.isChecked;
    void toggle(T row) => widget.onChecked?.call(row, !checked!(row));
    return WinXpRows<T>(
      autofocus: widget.autofocus,
      values: widget.rows,
      mergeSemantics: checked == null,
      onPressedAt: checked == null
          ? null
          : (row, at) {
              if (at == null || at / grid.unit >= boxRoom) {
                return false;
              }
              toggle(row);
              return true;
            },
      onKey: checked == null
          ? null
          : (event, _) {
              if (event.logicalKey != LogicalKeyboardKey.space ||
                  widget.selected.isEmpty) {
                return KeyEventResult.ignored;
              }
              if (event is KeyDownEvent) widget.selected.forEach(toggle);
              return KeyEventResult.handled;
            },
      selected: widget.selected,
      onSelected: widget.onSelected,
      multiple: widget.multiple,
      labelOf: widget.columns.isEmpty ? null : widget.columns.first.textOf,
      onActivate: widget.onActivate,
      rowHeight: height,
      width: _widths.fold(0, (sum, width) => sum + width) * times,
      background: base.backgroundColor,
      mouseCursor: winXpCursor(layers),
      semanticLabel: widget.semanticLabel,
      head: _head(
        context,
        words,
        // Something to press only when it sorts.
        widget.onSort == null ? 7 + line : winXpRowHeight(context, 7 + line),
        times,
      ),
      painter: switch (widget.sortColumnIndex) {
        final sorted? when sorted < _widths.length => (canvas) => canvas.rect(
          _widths.take(sorted).fold(0, (sum, width) => sum + width) * times,
          0,
          _widths[sorted] * times,
          canvas.height,
          winXpSortedGround(base.backgroundColor ?? c.field),
        ),
        _ => null,
      },
      rowBuilder: (context, index, row) {
        final value = widget.rows[index];
        final look = WinXpStyleOf(layers, {
          if (row.chosen) WidgetState.selected,
        });
        final above = (height - line) ~/ 2;
        final icon = widget.iconOf?.call(value);
        final letters = widget.isBold?.call(value) ?? false
            ? words.copyWith(fontWeight: FontWeight.w700)
            : words;
        final mark = checked == null
            ? null
            : Semantics(
                container: true,
                label: widget.columns.first.textOf(value),
                checked: checked(value),
                enabled: widget.onChecked != null,
                onTap: widget.onChecked == null ? null : () => toggle(value),
                child: WinXpPaint(
                  minSize: (boxRoom, height),
                  painter: (canvas) {
                    final at = (
                      x: touch ? 9 : 3,
                      y: (canvas.height - box) ~/ 2,
                      w: 13,
                      h: 13,
                    );
                    final disabled = widget.onChecked == null;
                    canvas.surface(
                      winXpTickBoxLook(c, disabled: disabled),
                      area: at,
                      times: times,
                    );
                    if (!checked(value)) return;
                    canvas.surface(
                      winXpTickSign(disabled ? c.disabledLine : c.mark),
                      area: at,
                      times: times,
                      directional: false,
                    );
                  },
                ),
              );
        final whole = widget.fullRowSelect;
        final Widget cells = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, column) in widget.columns.indexed)
              SizedBox(
                width: grid.size(_widths[i] * times),
                child: i == 0
                    ? _first(
                        context,
                        Text(column.textOf(value)),
                        box: mark,
                        icon: icon,
                        row: whole ? null : row,
                        color: look.foregroundColor ?? row.ink(c),
                        look: look,
                        words: letters,
                        above: above,
                        below: height - line - above,
                      )
                    : winXpPadding(
                        context,
                        winXpLabel(
                          context,
                          Text(column.textOf(value)),
                          style: letters,
                          color: whole
                              ? look.foregroundColor ?? row.ink(c)
                              : base.foregroundColor ?? c.fieldText,
                          alignment: _alignmentOf(column),
                        ),
                        start: 5,
                        top: above,
                        end: 7,
                      ),
              ),
          ],
        );
        if (!whole) return cells;
        return WinXpPaint(
          painter: (canvas) => row.paint(
            canvas,
            c,
            color: row.active ? look.backgroundColor : null,
            field: base.backgroundColor,
            start: 4,
            width: _widths.fold(0, (sum, width) => sum + width) * times - 4,
          ),
          child: cells,
        );
      },
    );
  }

  // The room of a checkbox at the start of a row, in pixels.
  static const int _boxRoom = 18;

  static AlignmentGeometry _alignmentOf(WinXpTableColumn<Object?> column) =>
      column.numeric
      ? AlignmentDirectional.topEnd
      : AlignmentDirectional.topStart;

  // The first cell. Its words show whether the row is chosen, unless the whole
  // row does.
  Widget _first(
    BuildContext context,
    Widget label, {
    required Widget? box,
    required Widget? icon,
    required WinXpRowState? row,
    required Color color,
    required WinXpStyleOf look,
    required TextStyle words,
    required int above,
    required int below,
  }) {
    final c = WinXpTheme.of(context).colors;
    final grid = WinXpGrid.of(context);
    return Row(
      children: [
        ?box,
        if (box == null) SizedBox(width: grid.size(4)),
        if (icon != null)
          winXpPadding(
            context,
            SizedBox.square(
              dimension: grid.size(16 * winXpTimesOf(context, words)),
              child: icon,
            ),
          ),
        Flexible(
          child: WinXpPaint(
            painter: (canvas) => row?.paint(
              canvas,
              c,
              color: row.active ? look.backgroundColor : null,
            ),
            child: winXpPadding(
              context,
              winXpLabel(context, label, style: words, color: color),
              start: 1,
              top: above,
              end: 6,
              bottom: below,
            ),
          ),
        ),
      ],
    );
  }

  Widget _head(BuildContext context, TextStyle words, int height, int times) {
    final c = WinXpTheme.of(context).colors;
    final grid = WinXpGrid.of(context);
    final line = winXpLineOf(context, words);
    final (shade, light) = winXpColumnLines(c);
    Widget piece(Set<WidgetState> states, {int? at}) {
      final column = at == null ? null : widget.columns[at];
      final pressed = states.contains(WidgetState.pressed);
      Widget? label;
      if (column != null) {
        label = winXpLabel(
          context,
          Text(column.label),
          style: words,
          color: c.text,
          alignment: _alignmentOf(column),
        );
        if (at != null && widget.sortColumnIndex == at) {
          final sign = WinXpPaint(
            size: (9 * times, 5 * times),
            painter: (canvas) => canvas.surface(
              winXpSortSign(c.line, ascending: widget.sortAscending),
              area: (x: 0, y: 0, w: 9, h: 5),
              times: times,
            ),
          );
          // Well apart, as long as there is room for it.
          final free =
              (_widths[at] - 24) * times -
              winXpWidthOf(context, column.label, words);
          final gap = free.clamp(4 * times, 12 * times);
          label = Row(
            mainAxisAlignment: column.numeric
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (column.numeric)
                winXpPadding(context, sign, top: 4 * times, end: gap),
              Flexible(child: label),
              if (!column.numeric)
                winXpPadding(context, sign, start: gap, top: 4 * times),
            ],
          );
        }
        final by = pressed ? 1 : 0, above = (height - line) ~/ 2;
        label = winXpPadding(
          context,
          label,
          start: 8 + by,
          top: above + by,
          end: 7 - by,
          bottom: height - line - above - by,
        );
      }
      return WinXpPaint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          canvas.surface(
            winXpHeadLook(
              c,
              hovered: states.contains(WidgetState.hovered),
              pressed: pressed,
            ),
          );
          if (at == null) return;
          canvas
            ..rect(w - 2, 3, 1, h - 7, shade)
            ..rect(w - 1, 3, 1, h - 7, light);
        },
        child: SizedBox.expand(child: label),
      );
    }

    final sort = widget.onSort, sorted = widget.sortColumnIndex;
    return SizedBox(
      height: grid.size(height),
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
                        ? piece(const {}, at: i)
                        : ExcludeFocus(
                            child: RawPressableHeading(
                              child: RawButton(
                                onPressed: () => sort(
                                  i,
                                  sorted != i || !widget.sortAscending,
                                ),
                                semanticLabel: widget.columns[i].label,
                                semanticValue: sorted == i
                                    ? RawWidgetsLocalizations.of(context)
                                          .dataTableSortedHint(
                                            widget.sortAscending
                                                ? RawSortDirection.ascending
                                                : RawSortDirection.descending,
                                          )
                                    : null,
                                excludeSemantics: true,
                                mouseCursor: SystemMouseCursors.basic,
                                builder: (context, states, _) =>
                                    piece(states, at: i),
                              ),
                            ),
                          ),
                  ),
                // The rest has no end to see.
                Expanded(child: piece(const {})),
              ],
            ),
            for (final (i, _) in widget.columns.indexed)
              _edgeOf(i, height, times),
          ],
        ),
      ),
    );
  }

  // The edge of column [i], which can be dragged.
  Widget _edgeOf(int i, int height, int times) {
    final grid = WinXpGrid.of(context);
    final end =
        _widths.take(i + 1).fold(0, (sum, width) => sum + width) * times;
    final reach = RawTapTargets.of(context).sizeOn().isEmpty ? 4 : 10;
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
              _widths[i] = math.max(8, _from + (rtl ? -by : by));
            });
          },
          onHorizontalDragEnd: (_) => _dragged = null,
          onHorizontalDragCancel: () => _dragged = null,
        ),
      ),
    );
  }
}
