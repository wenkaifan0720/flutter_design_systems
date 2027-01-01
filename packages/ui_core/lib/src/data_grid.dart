/// A table of thousands of rows that scrolls both ways.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'data_table.dart';
import 'filter.dart' show RawFilterWords;
import 'internal/column_handling.dart';
import 'internal/grid_viewport.dart';
import 'localizations.dart';
import 'money.dart';
import 'motion.dart';
import 'pressable.dart';
import 'table_columns.dart';

/// The side of a [RawDataGrid] at which a column stays while the others scroll.
///
/// {@category Data display}
enum RawDataGridPin {
  /// Before the others.
  start,

  /// After the others.
  end,
}

/// A column of a [RawDataGrid].
///
/// Numbers, money and dates are written in the app's language.
///
/// {@category Data display}
@immutable
class RawDataGridColumn<R extends Object> extends RawDataColumn<R> {
  /// A column with what [textOf] says of a row, for a type of your own. Give a
  /// [sortKey] for people to sort by it.
  const RawDataGridColumn({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    super.sortKey,
    super.numeric,
    required String Function(R row) this._textOf,
    this.valueOf,
  }) : _write = null;

  /// A column with text. It sorts from A to Z, capitals or not.
  RawDataGridColumn.text({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    bool sortable = true,
    required String? Function(R row) this.valueOf,
  }) : _textOf = null,
       _write = null,
       super(
         sortKey: sortable
             ? ((row) => _Last(valueOf(row)?.toLowerCase()))
             : null,
       );

  /// A column with numbers. [fractionDigits] is how many decimals each has; null
  /// is as many as it needs, up to three.
  RawDataGridColumn.number({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    bool sortable = true,
    int? fractionDigits,
    required num? Function(R row) this.valueOf,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context)
               .formatDecimal(value as num, fractionDigits: fractionDigits)),
       super(
         numeric: true,
         sortKey: sortable ? ((row) => _Last(valueOf(row))) : null,
       );

  /// A column with amounts of money. It sorts by the amount, and by the currency
  /// first if there are several.
  RawDataGridColumn.money({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    bool sortable = true,
    required RawMoney? Function(R row) this.valueOf,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context).formatMoney(value as RawMoney)),
       super(
         numeric: true,
         sortKey: sortable
             ? ((row) => _Last(switch (valueOf(row)) {
                 null => null,
                 final amount => _Amount(amount),
               }))
             : null,
       );

  /// A column with dates. The day is the one that the [DateTime] has in its own
  /// time zone, so give a time in UTC as `toLocal()`.
  RawDataGridColumn.date({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    bool sortable = true,
    required DateTime? Function(R row) this.valueOf,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context)
               .formatMediumDate(value as DateTime)),
       super(sortKey: sortable ? ((row) => _Last(valueOf(row))) : null);

  /// A column with yes or no, for a check mark: see [RawDataGridCell.value].
  RawDataGridColumn.yesNo({
    required super.id,
    required super.label,
    super.labelWidget,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.pinned,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
    bool sortable = true,
    required bool? Function(R row) this.valueOf,
  }) : _textOf = null,
       _write = ((value, context) => value as bool
           ? RawFilterWords.of(context).yesLabel
           : RawFilterWords.of(context).noLabel),
       super(
         sortKey: sortable
             ? ((row) => _Last(switch (valueOf(row)) {
                 null => null,
                 final yes => yes ? 1 : 0,
               }))
             : null,
       );

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width.
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Where it stays while the others scroll; null scrolls with them.
  ///
  /// The pinned columns scroll too where they would take more than half of the
  /// width, such as on a phone.
  final RawDataGridPin? pinned;

  /// Whether people can change its width.
  final bool resizable;

  /// Whether people can move it. A pinned column stays among the pinned ones.
  final bool movable;

  /// Whether people can hide it. Your app still can, in the [RawTableLayout].
  final bool hideable;

  /// Whether it is hidden until people show it, or your app does
  /// ([RawTableLayout.withColumn]).
  final bool startsHidden;

  /// The value of a row, such as a [num] or a [DateTime].
  final Object? Function(R row)? valueOf;

  final String Function(R row)? _textOf;
  final String Function(Object value, BuildContext context)? _write;

  /// What the cell of [row] says, in the language at [context].
  String textOf(R row, BuildContext context) {
    if (_textOf case final textOf?) return textOf(row);
    final value = valueOf!(row);
    if (value == null) return '';
    return _write?.call(value, context) ?? '$value';
  }

  RawTableColumn get _place => RawTableColumn(
    id: id,
    label: label,
    width: width,
    minWidth: minWidth,
    maxWidth: maxWidth,
    resizable: resizable,
    movable: movable,
    hideable: hideable,
    startsHidden: startsHidden,
  );
}

// A value to sort by; nothing comes last.
@immutable
class _Last implements Comparable<_Last> {
  const _Last(this.value);

  final Comparable<Object?>? value;

  @override
  int compareTo(_Last other) => switch ((value, other.value)) {
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
    (final a?, final b?) => a.compareTo(b),
  };
}

@immutable
class _Amount implements Comparable<_Amount> {
  const _Amount(this.of);

  final RawMoney of;

  @override
  int compareTo(_Amount other) {
    final currency = of.currency.compareTo(other.of.currency);
    return currency != 0
        ? currency
        : of.minorUnits.compareTo(other.of.minorUnits);
  }
}

/// Holds the rows of a [RawDataGrid], and how they are filtered, sorted and
/// selected. You create it and dispose it.
///
/// ```dart
/// RawDataGridController<Uri>(
///   rows: servers,
///   columns: [
///     RawDataGridColumn.text(
///       id: 'host',
///       label: 'Host',
///       valueOf: (server) => server.host,
///     ),
///     RawDataGridColumn.number(
///       id: 'port',
///       label: 'Port',
///       width: 80,
///       valueOf: (server) => server.port,
///     ),
///   ],
/// )
/// ```
///
/// {@category Data display}
class RawDataGridController<R extends Object>
    extends RawDataTableController<R> {
  /// A grid of [rows] with [columns].
  RawDataGridController({
    required super.rows,
    required List<RawDataGridColumn<R>> super.columns,
    super.rowKey,
    super.filter,
    super.cycleToUnsorted,
  });

  @override
  List<RawDataGridColumn<R>> get columns =>
      super.columns as List<RawDataGridColumn<R>>;

  /// How many rows the grid shows.
  int get rowCount => filteredRows.length;

  /// The row at [index] among those that the grid shows.
  R rowAt(int index) => filteredRows[index];
}

/// What a cell of a [RawDataGrid] is drawn from.
///
/// {@category Data display}
@immutable
class RawDataGridCell<R extends Object> {
  /// Made by the grid.
  const RawDataGridCell({
    required this.row,
    required this.index,
    required this.column,
    required this.text,
    required this.states,
  });

  /// The row's data.
  final R row;

  /// The place of the row in the grid, from 0.
  final int index;

  /// The column.
  final RawDataGridColumn<R> column;

  /// What the cell says.
  final String text;

  /// The states: [WidgetState.hovered] while a mouse is over the row,
  /// [WidgetState.selected] in a selected row, and [WidgetState.dragged] while
  /// the column is moved, when the cell lies over others.
  final Set<WidgetState> states;

  /// The value, for a cell that doesn't show its [text].
  Object? get value => column.valueOf?.call(row);
}

/// What a heading of a [RawDataGrid] is drawn from.
///
/// {@category Data display}
@immutable
class RawDataGridHeading<R extends Object> {
  /// Made by the grid.
  const RawDataGridHeading({
    required this.column,
    required this.sort,
    required this.states,
  });

  /// The column.
  final RawDataGridColumn<R> column;

  /// How the grid is sorted by it; null when it isn't.
  final RawSortDirection? sort;

  /// The states; [WidgetState.dragged] while the column is moved, when the
  /// heading lies over others.
  final Set<WidgetState> states;
}

/// A table of thousands of rows, each [rowExtent] high, that scrolls down under
/// its headings and sideways.
///
/// It builds only the cells on the screen. For some dozens of rows, each as high
/// as its words, there is [RawDataTable].
///
/// A press on a heading sorts. People make the columns wider, move them and hide
/// them as in [RawTableColumns], with [layout] and [onLayoutChanged]. It is as
/// large as it may be, so give it a height.
///
/// ```dart
/// RawDataGrid<Uri>(
///   controller: controller,
///   semanticLabel: 'Servers',
///   rowExtent: 32,
///   headingBuilder: (context, heading) => Text(heading.column.label),
///   cellBuilder: (context, cell) => Text(cell.text),
/// )
/// ```
///
/// {@category Data display}
class RawDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const RawDataGrid({
    super.key,
    required this.controller,
    this.semanticLabel,
    required this.rowExtent,
    double? headingExtent,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onChooseColumns,
    this.moveAfterHold = false,
    this.motion = const RawMotion.timed(
      duration: Duration(milliseconds: 100),
      curve: Curves.easeOut,
    ),
    this.edgeExtent = 6,
    this.edgeBuilder,
    required this.headingBuilder,
    required this.cellBuilder,
  }) : headingExtent = headingExtent ?? rowExtent;

  /// Holds the rows and the columns. You create it and dispose it.
  final RawDataGridController<R> controller;

  /// What a screen reader calls the grid.
  final String? semanticLabel;

  /// How high each row is. Let it grow with the text
  /// ([MediaQuery.textScalerOf]).
  final double rowExtent;

  /// How high the headings are: [rowExtent] unless you say.
  final double headingExtent;

  /// The widths and the order people chose, as [onLayoutChanged] gave them.
  final RawTableLayout layout;

  /// Called with the new layout when people have changed it. Null: they can't.
  final ValueChanged<RawTableLayout>? onLayoutChanged;

  /// Opens your menu that hides and shows columns, at the heading of a column,
  /// with what [RawTableColumns.choicesOf] gives for the heading's context.
  /// Shift+F10 and the menu key ask for it on a heading that has the keyboard,
  /// and a screen reader has it as an action. Null: there is none.
  final void Function(BuildContext heading, String id)? onChooseColumns;

  /// Whether a mouse has to hold a heading too before it moves, as a finger
  /// does.
  final bool moveAfterHold;

  /// How the columns glide to their new places.
  final RawMotion motion;

  /// How wide the area is at the end of a heading that people drag to make the
  /// column wider: a few pixels for a mouse, and more for a finger.
  final double edgeExtent;

  /// Draws that area; [WidgetState.dragged] is in the states while it is held. A
  /// finger needs to see a grip there. Null draws nothing, which will do for a
  /// mouse: its pointer changes over it.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  edgeBuilder;

  /// Builds a heading.
  final Widget Function(BuildContext context, RawDataGridHeading<R> heading)
  headingBuilder;

  /// Builds a cell.
  final Widget Function(BuildContext context, RawDataGridCell<R> cell)
  cellBuilder;

  @override
  State<RawDataGrid<R>> createState() => _RawDataGridState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDataGridController<R>>('controller', controller),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('rowExtent', rowExtent))
      ..add(
        DoubleProperty('headingExtent', headingExtent, defaultValue: rowExtent),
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
        ObjectFlagProperty<void Function(BuildContext heading, String id)?>.has(
          'onChooseColumns',
          onChooseColumns,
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
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.timed(
            duration: Duration(milliseconds: 100),
            curve: Curves.easeOut,
          ),
        ),
      )
      ..add(DoubleProperty('edgeExtent', edgeExtent, defaultValue: 6))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('edgeBuilder', edgeBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawDataGridHeading<R> heading)
        >.has('headingBuilder', headingBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawDataGridCell<R> cell)
        >.has('cellBuilder', cellBuilder),
      );
  }
}

class _RawDataGridState<R extends Object> extends State<RawDataGrid<R>>
    with TickerProviderStateMixin, ColumnHandling {
  final _down = ScrollController(), _along = ScrollController();
  final _view = GlobalKey();
  // Where a mouse is, and over which row.
  Offset? _mouse;
  final _hovered = ValueNotifier<int?>(null);

  RenderGridViewport? get _grid =>
      _view.currentContext?.findRenderObject() as RenderGridViewport?;

  @override
  late List<RawTableColumn> columns = _places;

  List<RawTableColumn> get _places => [
    for (final column in widget.controller.columns) column._place,
  ];

  @override
  List<int> get zones => [
    for (final column in widget.controller.columns)
      switch (column.pinned) {
        RawDataGridPin.start => -1,
        null => 0,
        RawDataGridPin.end => 1,
      },
  ];

  @override
  bool scrolls(int i) => model.zoneOf(i) == 0 || !(_grid?.pins ?? true);

  @override
  RawTableLayout get layout => widget.layout;

  @override
  ValueChanged<RawTableLayout>? get onLayoutChanged => widget.onLayoutChanged;

  @override
  bool get moveAfterHold => widget.moveAfterHold;

  @override
  RawMotion get motion => widget.motion;

  @override
  ScrollController get sideways => _along;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _down.addListener(_hover);
  }

  @override
  void didUpdateWidget(RawDataGrid<R> old) {
    super.didUpdateWidget(old);
    if (widget.controller != old.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    final before = columns;
    columns = _places;
    syncColumns(before);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _down.dispose();
    _along.dispose();
    _hovered.dispose();
    super.dispose();
    _delegate.dispose();
  }

  void _changed() => setState(() {});

  // The rows go on under a mouse that stands still.
  void _hover() => _hovered.value = switch (_mouse) {
    null => null,
    final at => _grid?.rowAt(at),
  };

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        rtl = Directionality.of(context) == TextDirection.rtl;
    return ColumnScope(
      state: this,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          MouseRegion(
            onHover: (event) {
              _mouse = _grid?.globalToLocal(event.position);
              _hover();
            },
            onExit: (_) {
              _mouse = null;
              _hover();
            },
            child: GridScrollView(
              viewportKey: _view,
              verticalDetails: ScrollableDetails.vertical(controller: _down),
              horizontalDetails: ScrollableDetails.horizontal(
                controller: _along,
                reverse: rtl,
              ),
              columns: model,
              rowCount: controller.rowCount,
              rowExtent: widget.rowExtent,
              headingExtent: widget.headingExtent,
              semanticLabel: widget.semanticLabel,
              delegate: _delegate..refresh(),
            ),
          ),
          Positioned.fill(child: cursorOverAll()),
        ],
      ),
    );
  }

  late final _delegate = GridDelegate(_part);

  Widget? _part(BuildContext context, ChildVicinity at) {
    final ChildVicinity(xIndex: x, yIndex: y) = at;
    final controller = widget.controller, count = controller.columns.length;
    if (x >= count || y > controller.rowCount) return null;
    // A picture of its own, so that the others aren't painted again with it.
    return RepaintBoundary(
      child: Semantics(
        container: true,
        role: y == 0 ? SemanticsRole.columnHeader : SemanticsRole.cell,
        child: IndexedSemantics(
          index: RenderGridViewport.cellIndex(x, y, count),
          child: y == 0
              ? _heading(x)
              : _Cell(
                  grid: this,
                  row: controller.rowAt(y - 1),
                  index: y - 1,
                  column: x,
                ),
        ),
      ),
    );
  }

  Widget _heading(int i) {
    final controller = widget.controller, column = controller.columns[i];
    final sort = controller.sortOf(column.id);
    Widget heading(BuildContext context, Set<WidgetState> states) =>
        ValueListenableBuilder(
          valueListenable: movingId,
          builder: (context, moving, _) => widget.headingBuilder(
            context,
            RawDataGridHeading(
              column: column,
              sort: sort,
              states: {...states, if (moving == column.id) WidgetState.dragged},
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        ColumnHeading(
          table: this,
          index: i,
          onChooseColumns: widget.onChooseColumns,
          child: column.sortable
              ? RawButton(
                  onPressed: () => controller.sort(column.id),
                  semanticLabel: column.label,
                  semanticValue: sort == null
                      ? null
                      : RawWidgetsLocalizations.of(context)
                            .dataTableSortedHint(sort),
                  excludeSemantics: true,
                  builder: (context, states, _) => heading(context, states),
                )
              : heading(context, const {}),
        ),
        if (canSize(i))
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: column.pinned == RawDataGridPin.end ? 0 : null,
            end: column.pinned == RawDataGridPin.end ? null : 0,
            width: widget.edgeExtent,
            child: ColumnEdge(
              table: this,
              index: i,
              before: 0,
              after: 0,
              builder: widget.edgeBuilder,
            ),
          ),
      ],
    );
  }
}

class _Cell<R extends Object> extends StatefulWidget {
  const _Cell({
    required this.grid,
    required this.row,
    required this.index,
    required this.column,
  });

  final _RawDataGridState<R> grid;
  final R row;
  final int index, column;

  @override
  State<_Cell<R>> createState() => _CellState<R>();
}

// It is built again only when one of its own states changes.
class _CellState<R extends Object> extends State<_Cell<R>> {
  late Set<WidgetState> _states = _now;

  RawDataGridColumn<R> get _column =>
      widget.grid.widget.controller.columns[widget.column];

  Set<WidgetState> get _now => {
    if (widget.grid._hovered.value == widget.index) WidgetState.hovered,
    if (widget.grid.movingId.value == _column.id) WidgetState.dragged,
    if (widget.grid.widget.controller.isSelected(widget.row))
      WidgetState.selected,
  };

  void _look() {
    final now = _now;
    if (!setEquals(now, _states)) setState(() => _states = now);
  }

  @override
  void initState() {
    super.initState();
    widget.grid._hovered.addListener(_look);
    widget.grid.movingId.addListener(_look);
  }

  @override
  void didUpdateWidget(_Cell<R> old) {
    super.didUpdateWidget(old);
    _states = _now;
  }

  @override
  void dispose() {
    widget.grid._hovered.removeListener(_look);
    widget.grid.movingId.removeListener(_look);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.grid.widget.cellBuilder(
    context,
    RawDataGridCell(
      row: widget.row,
      index: widget.index,
      column: _column,
      text: _column.textOf(widget.row, context),
      states: _states,
    ),
  );
}
