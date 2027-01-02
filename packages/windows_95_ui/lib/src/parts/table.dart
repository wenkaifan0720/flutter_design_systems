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
import 'rows.dart';

/// A column of a [Win95Table].
///
/// {@category Lists}
@immutable
class Win95TableColumn<T> {
  /// A column named [label] with the text of [textOf].
  const Win95TableColumn({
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
/// The rows are chosen as in a [Win95ListBox]. Only the first column shows what is
/// chosen. Give the table a height.
///
/// ```dart
/// Win95Table<File>(
///   columns: [
///     Win95TableColumn(label: 'Name', textOf: (file) => file.name, width: 120),
///     Win95TableColumn(label: 'Size', textOf: (file) => file.size, numeric: true),
///   ],
///   rows: files,
///   selected: chosen,
///   onSelected: (files) => setState(() => chosen = files),
///   onActivate: open,
/// )
/// ```
///
/// {@category Lists}
class Win95Table<T extends Object> extends StatefulWidget {
  /// A table of [rows].
  const Win95Table({
    super.key,
    required this.columns,
    required this.rows,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.onActivate,
    this.onSort,
    this.iconOf,
    this.isBold,
    this.isChecked,
    this.onChecked,
    this.flatCheckboxes = false,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns, from the start to the end.
  final List<Win95TableColumn<T>> columns;

  /// The rows, from top to bottom.
  final List<T> rows;

  /// The chosen rows.
  final Set<T> selected;

  /// Called with the chosen rows; null when none can be chosen.
  final ValueChanged<Set<T>>? onSelected;

  /// Whether several can be chosen, with Ctrl or Shift and a click. On a Mac it
  /// is Cmd.
  final bool multiple;

  /// Called for a row with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// Called with the index of a column whose name is pressed, to sort [rows] by
  /// it; null when the names can't be pressed.
  final ValueChanged<int>? onSort;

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

  /// Whether the checkboxes have one line round them in place of a sunk edge,
  /// which is quieter in a long list.
  final bool flatCheckboxes;

  /// Whether it takes the focus when it first appears, on the chosen row: there it
  /// shows what is chosen.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.tableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95Table<T>> createState() => _Win95TableState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('columns', columns.map((c) => c.label)))
      ..add(IntProperty('rows', rows.length))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95TableState<T extends Object> extends State<Win95Table<T>> {
  // The width of each column, in pixels, for text of the usual size.
  late List<int> _widths = _given;
  // The column whose edge is dragged, and how wide it was.
  int? _dragged;
  int _from = 0;
  double _start = 0;

  List<int> get _given => [for (final column in widget.columns) column.width];

  @override
  void didUpdateWidget(Win95Table<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals([for (final column in old.columns) column.width], _given)) {
      _widths = _given;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [widget.style, theme.tableStyle];
    final base = Win95StyleOf(layers, const {});
    final words = base.text(theme.textTheme.body);
    final line = win95LineOf(context, words);
    final height = win95RowHeight(context, 4 + line);
    final times = win95TimesOf(context, words);
    final touch = Win95Theme.isTouched(context);
    final box = win95TickBoxSize(context);
    final boxRoom = touch ? 32 : _boxRoom;
    final checked = widget.isChecked;
    void toggle(T row) => widget.onChecked?.call(row, !checked!(row));
    return Win95Rows<T>(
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
      mouseCursor: win95Cursor(layers),
      semanticLabel: widget.semanticLabel,
      head: _head(context, words, height, times),
      rowBuilder: (context, index, row) {
        final value = widget.rows[index];
        final look = Win95StyleOf(layers, {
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
                child: Win95Paint(
                  minSize: (boxRoom, height),
                  painter: (canvas) => win95TickBox(
                    canvas,
                    c,
                    at: (
                      canvas.textDirection == TextDirection.rtl
                          ? canvas.width - box - (touch ? 9 : 3)
                          : (touch ? 9 : 3),
                      (canvas.height - box) ~/ 2,
                    ),
                    size: box,
                    checked: checked(value),
                    flat: widget.flatCheckboxes,
                  ),
                ),
              );
        return Row(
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
                        row: row,
                        look: look,
                        words: letters,
                        above: above,
                        below: height - line - above,
                      )
                    : win95Padding(
                        context,
                        win95Label(
                          context,
                          Text(column.textOf(value)),
                          style: letters,
                          color: base.foregroundColor ?? c.fieldText,
                          alignment: _alignmentOf(column),
                        ),
                        start: 6,
                        top: above,
                        end: 6,
                      ),
              ),
          ],
        );
      },
    );
  }

  // The room of a checkbox at the start of a row, in pixels.
  static const int _boxRoom = 18;

  static AlignmentGeometry _alignmentOf(Win95TableColumn<Object?> column) =>
      column.numeric
      ? AlignmentDirectional.topEnd
      : AlignmentDirectional.topStart;

  // The first cell, whose words show whether the row is chosen.
  Widget _first(
    BuildContext context,
    Widget label, {
    required Widget? box,
    required Widget? icon,
    required Win95RowState row,
    required Win95StyleOf look,
    required TextStyle words,
    required int above,
    required int below,
  }) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    return Row(
      children: [
        ?box,
        if (icon != null)
          win95Padding(
            context,
            SizedBox.square(
              dimension: grid.size(16 * win95TimesOf(context, words)),
              child: icon,
            ),
            start: 2,
          ),
        Flexible(
          child: Win95Paint(
            painter: (canvas) => row.paint(
              canvas,
              c,
              color: row.active ? look.backgroundColor : null,
              filled: false,
            ),
            child: win95Padding(
              context,
              win95Label(
                context,
                label,
                style: words,
                color: look.foregroundColor ?? row.ink(c),
              ),
              start: 2,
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
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    final line = win95LineOf(context, words);
    final above = (height - line) ~/ 2;
    Widget piece(
      Set<WidgetState> states, {
      Win95TableColumn<T>? column,
      int more = 0,
    }) {
      final pressed = states.contains(WidgetState.pressed);
      final label = column == null
          ? null
          : win95Padding(
              context,
              win95Label(
                context,
                Text(column.label),
                style: words,
                color: c.text,
                alignment: _alignmentOf(column),
              ),
              start: 6,
              top: above,
              end: 6,
            );
      return Win95Paint(
        painter: (canvas) {
          final w = canvas.width + more, h = canvas.height;
          canvas.rect(0, 0, w, h, c.face);
          pressed
              ? canvas.outline(0, 0, w, h, c.shadow)
              : canvas.edge(
                  Win95Edge.button,
                  c,
                  area: (x: 0, y: 0, w: w, h: h),
                );
        },
        child: SizedBox.expand(
          child: label == null || !pressed
              ? label
              : win95Shift(context, 1, 1, label),
        ),
      );
    }

    final sort = widget.onSort;
    return Padding(
      padding: EdgeInsets.only(bottom: grid.size(2)),
      child: SizedBox(
        height: grid.size(height),
        child: ClipRect(
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, column) in widget.columns.indexed)
                    SizedBox(
                      width: grid.size(_widths[i] * times),
                      child: sort == null
                          ? piece(const {}, column: column)
                          : ExcludeFocus(
                              child: RawButton(
                                onPressed: () => sort(i),
                                mouseCursor: SystemMouseCursors.basic,
                                builder: (context, states, _) =>
                                    piece(states, column: column),
                              ),
                            ),
                    ),
                  // The rest has no end to see.
                  Expanded(child: piece(const {}, more: 2)),
                ],
              ),
              for (final (i, _) in widget.columns.indexed)
                _edgeOf(i, height, times),
            ],
          ),
        ),
      ),
    );
  }

  // The edge of column [i], which can be dragged.
  Widget _edgeOf(int i, int height, int times) {
    final grid = Win95Grid.of(context);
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
