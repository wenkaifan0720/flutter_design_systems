import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_cells.dart';
import 'rows.dart';

/// A column of a [MacOsXTable].
///
/// {@category Lists}
@immutable
class MacOsXTableColumn<T> {
  /// A column named [label] with the text of [textOf].
  const MacOsXTableColumn({
    required this.label,
    required this.textOf,
    this.width = 100,
    this.numeric = false,
  });

  /// The name at its top.
  final String label;

  /// The text of a row in this column.
  final String Function(T row) textOf;

  /// The width at first; larger text makes it as much wider. The user can drag the
  /// edge of its name. The last column takes the room that is left.
  final double width;

  /// Whether it has numbers, which stand at the end of the column.
  final bool numeric;
}

/// A list with columns, such as the files of a folder with their sizes.
///
/// The rows are chosen as in a [MacOsXList]. The name of the column that they
/// are sorted by is blue. Give the table a height.
///
/// ```dart
/// MacOsXTable<File>(
///   columns: [
///     MacOsXTableColumn(label: 'Name', textOf: (file) => file.name),
///     MacOsXTableColumn(label: 'Kind', textOf: (file) => file.kind),
///   ],
///   rows: files,
///   selected: chosen,
///   onSelected: (files) => setState(() => chosen = files),
///   sortColumn: column,
///   isAscending: isAscending,
///   onSort: sort,
/// )
/// ```
///
/// {@category Lists}
class MacOsXTable<T extends Object> extends StatefulWidget {
  /// A table of [rows].
  const MacOsXTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.onActivate,
    this.sortColumn,
    this.isAscending = true,
    this.onSort,
    this.iconOf,
    this.autofocus = false,
    this.isFramed = true,
    this.semanticLabel,
    this.style,
  });

  /// The columns, from the start to the end.
  final List<MacOsXTableColumn<T>> columns;

  /// The rows, from top to bottom, already sorted.
  final List<T> rows;

  /// The chosen rows.
  final Set<T> selected;

  /// Called with the chosen rows; null when none can be chosen.
  final ValueChanged<Set<T>>? onSelected;

  /// Whether several can be chosen, with Shift or Command and a click. On Windows
  /// and Linux it is Ctrl.
  final bool multiple;

  /// Called for a row with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// The index of the column that the [rows] are sorted by; null for none.
  final int? sortColumn;

  /// Whether the smallest is at the top.
  final bool isAscending;

  /// Called when the name of a column is pressed, to sort the [rows] by it. The
  /// column that they are sorted by already goes the other way round. Null when
  /// the names can't be pressed.
  // ignore: avoid_positional_boolean_parameters
  final void Function(int column, bool isAscending)? onSort;

  /// A picture before the first text of a row, 16 pixels large; null for none.
  final Widget? Function(T row)? iconOf;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it has a line round it. Without one it fills a window to its edges,
  /// as the files of a folder do.
  final bool isFramed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  @override
  State<MacOsXTable<T>> createState() => _MacOsXTableState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('columns', columns.map((c) => c.label)))
      ..add(IntProperty('rows', rows.length))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(IntProperty('sortColumn', sortColumn, defaultValue: null))
      ..add(
        FlagProperty('isAscending', value: isAscending, ifFalse: 'descending'),
      )
      ..add(
        FlagProperty('isFramed', value: isFramed, ifFalse: 'without a frame'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _MacOsXTableState<T extends Object> extends State<MacOsXTable<T>> {
  // The width of each column for text of the usual size.
  late List<double> _widths = _given;
  // The column whose edge is dragged, and how wide it was.
  int? _dragged;
  double _from = 0, _start = 0;

  static const double _least = 24;

  List<double> get _given => [
    for (final column in widget.columns) column.width,
  ];

  @override
  void didUpdateWidget(MacOsXTable<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals([for (final column in old.columns) column.width], _given)) {
      _widths = _given;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [widget.style, theme.listStyle];
    final base = RawStyleOf(layers, const {});
    final words = theme.textTheme.body.merge(base.textStyle);
    final scale = macOsXLineOf(context, words) / 16;
    final last = widget.columns.length - 1;
    return MacOsXRowsView<T>(
      values: widget.rows,
      selected: widget.selected,
      onSelected: widget.onSelected,
      multiple: widget.multiple,
      labelOf: widget.columns.isEmpty ? null : widget.columns.first.textOf,
      onActivate: widget.onActivate,
      rowHeight: MacOsXRowCells.heightOf(context, words),
      width: _widths.fold(0.0, (sum, width) => sum + width) * scale,
      background: base.backgroundColor,
      mouseCursor: macOsXCursor(layers),
      autofocus: widget.autofocus,
      isFramed: widget.isFramed,
      semanticLabel: widget.semanticLabel,
      headBuilder: (context, width) => _head(context, width, scale),
      rowBuilder: (context, index, {required isLit}) {
        final row = widget.rows[index];
        return MacOsXRowCells(
          isLit: isLit,
          layers: layers,
          words: words,
          icon: widget.iconOf?.call(row),
          cells: [
            for (final (i, column) in widget.columns.indexed)
              (
                text: column.textOf(row),
                width: i == last ? null : _widths[i] * scale,
                numeric: column.numeric,
              ),
          ],
        );
      },
    );
  }

  Widget _head(BuildContext context, double width, double scale) {
    final touched = MacOsXTheme.isTouched(context);
    final height = math.max(
      (17 * scale).roundToDouble(),
      touched ? RawTapTargets.of(context).sizeOn().height : 0.0,
    );
    final last = widget.columns.length - 1;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, _) in widget.columns.indexed)
                if (i == last)
                  Expanded(child: _name(context, i))
                else
                  SizedBox(width: _widths[i] * scale, child: _name(context, i)),
            ],
          ),
          for (var i = 0; i < last; i++)
            _edgeOf(i, height, scale, reach: touched ? 10 : 4),
        ],
      ),
    );
  }

  // The name of column [i], to sort by it.
  Widget _name(BuildContext context, int i) {
    final column = widget.columns[i], sort = widget.onSort;
    final isSorted = i == widget.sortColumn;
    Widget face(Set<WidgetState> states) => _Name(
      label: column.label,
      numeric: column.numeric,
      isSorted: isSorted,
      isAscending: widget.isAscending,
      isPressed: states.contains(WidgetState.pressed),
      isLast: i == widget.columns.length - 1,
    );
    if (sort == null) return Semantics(header: true, child: face(const {}));
    return ExcludeFocus(
      child: RawButton(
        onPressed: () => sort(i, !isSorted || !widget.isAscending),
        mouseCursor: SystemMouseCursors.basic,
        semanticHint: isSorted
            ? RawWidgetsLocalizations.of(context).dataTableSortedHint(
                widget.isAscending
                    ? RawSortDirection.ascending
                    : RawSortDirection.descending,
              )
            : null,
        builder: (context, states, _) => face(states),
      ),
    );
  }

  // The edge of column [i], which can be dragged.
  Widget _edgeOf(int i, double height, double scale, {required double reach}) {
    final end = _widths.take(i + 1).fold(0.0, (sum, width) => sum + width);
    return PositionedDirectional(
      start: end * scale - reach,
      top: 0,
      width: reach * 2,
      height: height,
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
            final by = (drag.globalPosition.dx - _start) / scale;
            setState(() {
              _widths = [..._widths];
              _widths[i] = math.max(
                _least,
                (_from + (rtl ? -by : by)).roundToDouble(),
              );
            });
          },
          onHorizontalDragEnd: (_) => _dragged = null,
          onHorizontalDragCancel: () => _dragged = null,
        ),
      ),
    );
  }
}

// How the name of a column looks.
class _Name extends StatelessWidget {
  const _Name({
    required this.label,
    required this.numeric,
    required this.isSorted,
    required this.isAscending,
    required this.isPressed,
    required this.isLast,
  });

  final String label;
  final bool numeric, isSorted, isAscending, isPressed, isLast;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final words = theme.textTheme.caption;
    final scale = macOsXLineOf(context, words) / 13;
    return MacOsXPaint(
      painter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        canvas
          ..shade(0, 0, width, height - 1, switch ((isSorted, isPressed)) {
            (false, false) => MacOsXGels.head,
            (false, true) => MacOsXGels.headPressed,
            (true, false) => MacOsXGels.headSorted,
            (true, true) => MacOsXGels.headSortedPressed,
          })
          ..rect(
            0,
            height - 1,
            width,
            1,
            canvas.lit(switch ((isSorted, isPressed)) {
              (false, _) => const Color(0xFF9B9B9B),
              (true, false) => const Color(0xFF83A3D0),
              (true, true) => const Color(0xFF6A89BB),
            }),
          );
        if (!isLast) {
          canvas.rect(
            width - 1,
            0,
            1,
            height - 1,
            Color(isSorted ? 0x38000A28 : 0x2E000000),
          );
        }
        if (!isSorted) return;
        // Its tip is up where the smallest is at the top.
        final middle = (height - 1) / 2, high = 7 * scale;
        canvas.fill(
          macOsXTriangle(
            width - 12 * scale,
            middle + (isAscending ? -high : high) / 2,
            8 * scale,
            isAscending ? high : -high,
          ),
          canvas.either(const Color(0xFF3F5F7F), const Color(0xFFCFE2FF)),
        );
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 4 * scale,
          end: (isSorted ? 20 : 4) * scale,
          bottom: 2 * scale,
        ),
        child: Align(
          alignment: numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: macOsXLabel(
            Text(label),
            style: words,
            color: theme.colors.text,
          ),
        ),
      ),
    );
  }
}
