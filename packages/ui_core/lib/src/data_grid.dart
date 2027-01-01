/// A table of thousands of rows that scrolls both ways.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'data_table.dart';
import 'filter.dart' show RawFilterWords;
import 'internal/announce.dart';
import 'internal/browser_focus.dart';
import 'internal/caret_past_edge.dart';
import 'internal/cell_text.dart';
import 'internal/column_handling.dart';
import 'internal/dates.dart';
import 'internal/decimal.dart' show decimalsOf;
import 'internal/edge_scroll.dart';
import 'internal/grid_viewport.dart';
import 'localizations.dart';
import 'money.dart';
import 'motion.dart';
import 'pressable.dart';
import 'table_columns.dart';
import 'text_field.dart';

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
/// Numbers, money and dates are written and read in the app's language.
///
/// With `withValue` people can change what is in it, where the grid has
/// [RawDataGrid.onRowsChanged]. It gives the row with another value in this
/// column, and doesn't change the one it gets. For a value that can't be there,
/// throw a [FormatException]: the editor stays open and shows its message.
///
/// ```dart
/// RawDataGridColumn<Uri>.number(
///   id: 'port',
///   label: 'Port',
///   valueOf: (server) => server.port,
///   withValue: (server, port) => port == null || port < 65536
///       ? server.replace(port: port?.toInt() ?? 0)
///       : throw const FormatException('Up to 65535'),
/// )
/// ```
///
/// {@category Data display}
@immutable
class RawDataGridColumn<R extends Object> extends RawDataColumn<R> {
  /// A column with what [textOf] says of a row, for a type of your own. Give a
  /// [sortKey] for people to sort by it. `withValue` gets the text that people
  /// typed.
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
    this._withValue,
  }) : _write = null,
       _copy = null,
       _plain = null,
       _read = null,
       _with = null,
       _isYesNo = false;

  /// A column with text. It sorts from A to Z, capitals or not. `withValue` gets
  /// an empty text when people empty the cell.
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
    this._withValue,
  }) : _textOf = null,
       _write = null,
       _copy = null,
       _plain = null,
       _read = null,
       _with = null,
       _isYesNo = false,
       super(
         sortKey: sortable
             ? ((row) => _Last(valueOf(row)?.toLowerCase()))
             : null,
       );

  /// A column with numbers. [fractionDigits] is how many decimals each has; null
  /// is as many as it needs, up to three. People type and copy all that there
  /// are. [withValue] gets null when they empty the cell.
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
    R Function(R row, num? value)? withValue,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context)
               .formatDecimal(value as num, fractionDigits: fractionDigits)),
       _copy = ((value, context) =>
           RawWidgetsLocalizations.of(context).formatDecimal(
             value as num,
             fractionDigits: math.max(
               fractionDigits ?? 0,
               decimalsOf(value.toDouble()),
             ),
           )),
       _plain = ((value, context) =>
           writeNumberPlain(value as num, RawWidgetsLocalizations.of(context))),
       _read = ((text, _, context) {
         final words = RawWidgetsLocalizations.of(context);
         return readNumber(text, words) ??
             (throw FormatException(words.numberUnreadableLabel));
       }),
       _withValue = null,
       _with = withValue == null
           ? null
           : ((row, value) => withValue(row, value as num?)),
       _isYesNo = false,
       super(
         numeric: true,
         sortKey: sortable ? ((row) => _Last(valueOf(row))) : null,
       );

  /// A column with amounts of money. It sorts by the amount, and by the currency
  /// first if there are several. [withValue] gets null when people empty the
  /// cell. What they type is in the currency that the cell has; [currencyOf] says
  /// which one it is in an empty cell, where nothing can be typed without it.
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
    R Function(R row, RawMoney? value)? withValue,
    String Function(R row)? currencyOf,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context).formatMoney(value as RawMoney)),
       _copy = null,
       _plain = ((value, context) => writeMoneyPlain(
         value as RawMoney,
         RawWidgetsLocalizations.of(context),
       )),
       _read = ((text, row, context) {
         final words = RawWidgetsLocalizations.of(context),
             currency = valueOf(row)?.currency ?? currencyOf?.call(row);
         return (currency == null ? null : readMoney(text, currency, words)) ??
             (throw FormatException(words.amountUnreadableLabel));
       }),
       _withValue = null,
       _with = withValue == null
           ? null
           : ((row, value) => withValue(row, value as RawMoney?)),
       _isYesNo = false,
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
  /// time zone, so give a time in UTC as `toLocal()`. [withValue] gets midnight
  /// of another day in local time, or null when people empty the cell.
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
    R Function(R row, DateTime? value)? withValue,
  }) : _textOf = null,
       _write = ((value, context) =>
           RawWidgetsLocalizations.of(context)
               .formatMediumDate(value as DateTime)),
       _copy = _numbersOf,
       _plain = _numbersOf,
       _read = ((text, _, context) {
         final words = RawWidgetsLocalizations.of(context);
         return readDate(text, words) ??
             (throw FormatException(words.dateUnreadableLabel));
       }),
       _withValue = null,
       _with = withValue == null
           ? null
           : ((row, value) => withValue(row, value as DateTime?)),
       _isYesNo = false,
       super(sortKey: sortable ? ((row) => _Last(valueOf(row))) : null);

  /// A column with yes or no, for a check box: see [RawDataGridCell.value] and
  /// [RawDataGridCell.onChanged]. Space and Enter turn it over.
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
    R Function(R row, bool value)? withValue,
  }) : _textOf = null,
       _write = ((value, context) => value as bool
           ? RawFilterWords.of(context).yesLabel
           : RawFilterWords.of(context).noLabel),
       _copy = null,
       _plain = null,
       _read = ((text, _, context) {
         final words = RawFilterWords.of(context);
         return readYesNo(text, yes: words.yesLabel, no: words.noLabel) ??
             (throw const FormatException());
       }),
       _withValue = null,
       _with = withValue == null
           ? null
           : ((row, value) => withValue(row, value as bool? ?? false)),
       _isYesNo = true,
       super(
         sortKey: sortable
             ? ((row) => _Last(switch (valueOf(row)) {
                 null => null,
                 final yes => yes ? 1 : 0,
               }))
             : null,
       );

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width. Larger text makes it wider, as it does
  /// [minWidth] and [maxWidth].
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Where it stays while the others scroll; null scrolls with them.
  ///
  /// The pinned columns scroll too where they would take more than half of the
  /// width, such as on a phone: those at the end first, then those at the start.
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
  // For a copy, where it isn't what the cell says.
  final String Function(Object value, BuildContext context)? _copy;
  // To be typed over, where it isn't what the cell says.
  final String Function(Object value, BuildContext context)? _plain;
  // The value that a text says, and the row with it. A column of texts has
  // [_withValue] in their place.
  final Object Function(String text, R row, BuildContext context)? _read;
  final R Function(R row, Object? value)? _with;
  final R Function(R row, String text)? _withValue;
  final bool _isYesNo;

  /// Whether people can change what is in it: it was given `withValue`.
  bool get isEditable => (_with ?? _withValue) != null;

  // A date in numbers ("11/26/2026"), which a spreadsheet in the same language
  // takes for a date.
  static String _numbersOf(Object value, BuildContext context) {
    final DateTime(:year, :month, :day) = value as DateTime;
    return RawWidgetsLocalizations.of(context).dateFieldPattern
        .replaceAllMapped(RegExp('d+|M+|y+'), (part) {
          final letters = part[0]!;
          final number = switch (letters[0]) {
            'd' => day,
            'M' => month,
            _ => year,
          };
          return '$number'.padLeft(letters.length, '0');
        });
  }

  /// What the cell of [row] says, in the language at [context].
  String textOf(R row, BuildContext context) {
    if (_textOf case final textOf?) return textOf(row);
    final value = valueOf!(row);
    if (value == null) return '';
    return _write?.call(value, context) ?? '$value';
  }

  // What an editor opens with.
  String _plainOf(R row, BuildContext context) =>
      switch ((_plain, valueOf?.call(row))) {
        (final plain?, final value?) => plain(value, context),
        _ => textOf(row, context),
      };

  // The row with what [text] says in this column, and the same one if it says
  // that already. Throws a [FormatException] if it can't be.
  R _put(R row, String text, BuildContext context) => _change(
    row,
    _withValue != null
        ? text
        : text.trim().isEmpty
        ? null
        : _read!(text, row, context),
    context,
  );

  R _change(R row, Object? value, BuildContext context) {
    if (_withValue case final withText?) {
      return value == textOf(row, context)
          ? row
          : withText(row, value! as String);
    }
    final before = valueOf!(row);
    final isSame = switch (before) {
      null => value == null || value == false,
      final DateTime day =>
        value is DateTime && dateOnly(day) == dateOnly(value),
      _ => value == before,
    };
    return isSame ? row : _with!(row, value);
  }

  // What a copy has of it: in quotes where it would be read as several cells.
  String _copyOf(R row, BuildContext context) {
    final text = switch ((_copy, valueOf?.call(row))) {
      (final copy?, final value?) => copy(value, context),
      _ => textOf(row, context),
    };
    return text.contains(RegExp('["\t\r\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  // The keys that a screen shows for it.
  TextInputType get _keyboard => switch ((_with, numeric)) {
    (null, _) => TextInputType.multiline,
    (_, true) => const TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    ),
    _ => TextInputType.datetime,
  };

  // Its place in the grid, whose text is [grown] times as large as usual.
  RawTableColumn _placed(double grown) => RawTableColumn(
    id: id,
    label: label,
    width: switch (width) {
      final width? => width * grown,
      null => null,
    },
    minWidth: minWidth * grown,
    maxWidth: maxWidth * grown,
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

/// The cells of a [RawDataGrid] that are selected: one, or all between two
/// corners.
///
/// {@category Data display}
@immutable
class RawDataGridRange {
  /// Made by the grid.
  const RawDataGridRange({
    required this.row,
    required this.column,
    required this.firstRow,
    required this.lastRow,
    required this.columns,
  });

  /// The row of the cell that has the keyboard, from 0.
  final int row;

  /// The id of its column.
  final String column;

  /// The first row, from 0.
  final int firstRow;

  /// The last row.
  final int lastRow;

  /// The ids of the columns, from start to end.
  final List<String> columns;

  /// How many cells there are.
  int get cellCount => (lastRow - firstRow + 1) * columns.length;

  /// Whether the cell of [column] in the row at [row] is one of them.
  bool contains(int row, String column) =>
      row >= firstRow && row <= lastRow && columns.contains(column);

  @override
  bool operator ==(Object other) =>
      other is RawDataGridRange &&
      other.row == row &&
      other.column == column &&
      other.firstRow == firstRow &&
      other.lastRow == lastRow &&
      listEquals(other.columns, columns);

  @override
  int get hashCode =>
      Object.hash(row, column, firstRow, lastRow, Object.hashAll(columns));

  @override
  String toString() =>
      'RawDataGridRange(rows $firstRow to $lastRow, ${columns.join(', ')})';
}

/// A row that people have changed in a [RawDataGrid].
///
/// {@category Data display}
@immutable
class RawDataGridChange<R extends Object> {
  /// Made by the grid.
  const RawDataGridChange({required this.before, required this.after});

  /// The row as it was.
  final R before;

  /// The row with the new values.
  final R after;

  @override
  String toString() => 'RawDataGridChange($before to $after)';
}

typedef _Place = ({int row, String column});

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
  }) : _keyOf = rowKey ?? ((row) => row),
       _isKeyed = rowKey != null;

  final Object Function(R row) _keyOf;
  final bool _isKeyed;

  @override
  List<RawDataGridColumn<R>> get columns =>
      super.columns as List<RawDataGridColumn<R>>;

  /// How many rows the grid shows.
  int get rowCount => filteredRows.length;

  /// The row at [index] among those that the grid shows.
  R rowAt(int index) => filteredRows[index];

  /// The selected cells, with the one that has the keyboard; null until people
  /// come to the grid. Listen to this, such as to add their values up: this
  /// controller's own listeners aren't called for them.
  ///
  /// Whole rows are selected apart from them, with [toggle].
  ValueListenable<RawDataGridRange?> get range => _range;
  final _range = ValueNotifier<RawDataGridRange?>(null);

  // The corners of the range. Shift moves the second one.
  _Place _from = (row: 0, column: ''), _to = (row: 0, column: '');
  // The rows that the range is in, and the keys of the one with the keyboard
  // and of those at the corners.
  List<R>? _seen;
  List<Object> _keys = const [];
  // The columns as the grid shows them.
  late List<String> _ids = [for (final column in columns) column.id];
  _RawDataGridState<R>? _grid;

  /// Selects the cell of [column] in the row at [row]. With [extend], as with
  /// Shift, it selects all from the one with the keyboard to this one.
  void selectCell(int row, String column, {bool extend = false}) {
    RangeError.checkValidIndex(row, filteredRows, 'row');
    assert(_ids.contains(column), 'The grid shows no column "$column".');
    final to = (row: row, column: column);
    extend && _range.value != null
        ? _select(from: _from, to: to)
        : _select(at: to, from: to, to: to);
  }

  /// Opens the cell with the keyboard for people to change it, as Enter does. A
  /// yes or no is turned over.
  void edit() => _grid?._edits();

  /// Copies the selected cells for a spreadsheet: each row in a line of its own,
  /// with a tab between two columns. Call it from a button or a menu; the grid
  /// does it itself for Ctrl+C, and for Command+C on a Mac.
  Future<void> copy() async => _grid?._copy();

  /// Copies the selected cells and empties those that can be changed, as Ctrl+X
  /// does.
  Future<void> cut() async => _grid?._cut();

  /// Puts what was copied in a spreadsheet or in a grid into the cells, from the
  /// first one that is selected, as Ctrl+V does. A single value goes into all
  /// that are selected. A browser may ask people whether your app may read what
  /// they copied; it doesn't ask for Ctrl+V.
  Future<void> paste() async => _grid?._pasteCopied();

  /// Empties the selected cells that can be changed, as Delete does.
  void clear() => _grid?._clear();

  // While the keyboard is in a row that was just changed, all rows stay where
  // they are: sorted anew, or filtered out, it would be gone from under it. The
  // keys of those rows, and of all in their places.
  Set<Object>? _held;
  List<Object> _places = const [];
  List<R>? _inPlace;

  void _hold(Iterable<R> changed) {
    if (sortColumn == null && query.isEmpty) return;
    if (_held == null) _places = [for (final row in filteredRows) _keyOf(row)];
    (_held ??= {}).addAll(changed.map(_keyOf));
  }

  void _letGo() => _held = _inPlace = null;

  @override
  List<R> get filteredRows {
    if (_held == null) return super.filteredRows;
    if (_inPlace case final rows?) return rows;
    final byKey = {for (final row in rows) _keyOf(row): row};
    return _inPlace = List.unmodifiable([
      for (final key in _places) byKey[key]!,
    ]);
  }

  @override
  set rows(List<R> rows) {
    if (_held != null) {
      final keys = {for (final row in rows) _keyOf(row)};
      if (rows.length != this.rows.length || !_places.every(keys.contains)) {
        _letGo();
      }
      _inPlace = null;
    }
    super.rows = rows;
  }

  @override
  set query(String query) {
    if (query != this.query) _letGo();
    super.query = query;
  }

  @override
  void sort(String id) {
    _letGo();
    super.sort(id);
  }

  @override
  void sortBy(
    String? id, [
    RawSortDirection direction = RawSortDirection.ascending,
  ]) {
    _letGo();
    super.sortBy(id, direction);
  }

  void _select({_Place? at, required _Place from, required _Place to}) {
    at ??= (row: _range.value!.row, column: _range.value!.column);
    _from = from;
    _to = to;
    final a = _ids.indexOf(from.column), b = _ids.indexOf(to.column);
    final columns = _ids.sublist(math.min(a, b), math.max(a, b) + 1),
        first = math.min(from.row, to.row),
        last = math.max(from.row, to.row);
    // It stays in the range, as near to where it was as it can.
    final there = (
      row: at.row.clamp(first, last),
      column: columns.contains(at.column)
          ? at.column
          : _ids.indexOf(at.column) < math.min(a, b)
          ? columns.first
          : columns.last,
    );
    _seen = filteredRows;
    _keys = [
      for (final row in [there.row, from.row, to.row]) _keyOf(rowAt(row)),
    ];
    _range.value = RawDataGridRange(
      row: there.row,
      column: there.column,
      firstRow: first,
      lastRow: last,
      columns: columns,
    );
    if (_held case final held? when !held.contains(_keys.first)) {
      _grid == null ? _settle() : _grid!._settle();
    }
  }

  // The rows that were changed go to their places.
  void _settle() {
    _letGo();
    notifyListeners();
  }

  // The keyboard stays with its row when the rows change.
  void _follow() {
    final range = _range.value;
    if (range == null || identical(filteredRows, _seen)) return;
    final rows = _seen = filteredRows;
    if (rows.isEmpty) {
      _range.value = null;
      return;
    }
    bool still(int row, Object key) =>
        row < rows.length && _keyOf(rows[row]) == key;
    if (still(range.row, _keys[0]) &&
        still(_from.row, _keys[1]) &&
        still(_to.row, _keys[2])) {
      return;
    }
    final at = rows.indexWhere((row) => _keyOf(row) == _keys[0]);
    selectCell(
      at < 0 ? math.min(range.row, rows.length - 1) : at,
      range.column,
    );
  }

  // The grid shows other columns, or in another order.
  void _show(List<String> ids) {
    final before = _ids, range = _range.value;
    _ids = ids;
    if (range == null || listEquals(before, ids)) return;
    final all = range.columns.length == before.length,
        from = all ? ids.first : _from.column,
        to = all ? ids.last : _to.column;
    if ([range.column, from, to].every(ids.contains)) {
      _select(
        from: (row: _from.row, column: from),
        to: (row: _to.row, column: to),
      );
      return;
    }
    final place = before.indexOf(range.column);
    selectCell(
      range.row,
      [
        range.column,
        ...before.skip(place + 1),
        ...before.take(place).toList().reversed,
        ...ids,
      ].firstWhere(ids.contains),
    );
  }

  @override
  void notifyListeners() {
    _follow();
    super.notifyListeners();
  }

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }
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
    this.onChanged,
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
  /// [WidgetState.focused] in the cell with the keyboard, [WidgetState.selected]
  /// in a selected row and in each of several selected cells,
  /// [WidgetState.dragged] while the column is moved, when the cell lies over
  /// others, and [WidgetState.scrolledUnder] in the pinned column that others
  /// scroll away under, for a line between them.
  final Set<WidgetState> states;

  /// Puts another value into the cell, for a check box or a switch in it: a
  /// [bool] in a column with yes or no. Null where people can't change it. Such a
  /// control takes no keyboard of its own, as Space turns it over from the cell.
  final ValueChanged<Object?>? onChanged;

  /// The value, for a cell that doesn't show its [text].
  Object? get value => column.valueOf?.call(row);
}

/// What the editor in a cell of a [RawDataGrid] is drawn from.
///
/// {@category Data display}
@immutable
class RawDataGridEditor<R extends Object> {
  /// Made by the grid.
  const RawDataGridEditor({
    required this.row,
    required this.index,
    required this.column,
    required this.field,
    required this.controller,
    required this.errorText,
    required this.submit,
    required this.cancel,
  });

  /// The row's data, as it still is.
  final R row;

  /// The place of the row in the grid, from 0.
  final int index;

  /// The column.
  final RawDataGridColumn<R> column;

  /// What people type in, with the [DefaultTextStyle] and the
  /// [DefaultSelectionStyle] round it. Draw it in a frame, always: it has the
  /// keyboard. Longer words make it higher, and the frame may grow over the rows
  /// below.
  final Widget field;

  /// The text in [field]: to put what people choose in a list or in a calendar
  /// beside it. Put such a thing in a [TextFieldTapRegion], or a press on it
  /// counts as one outside, which closes the editor.
  final TextEditingController controller;

  /// Why the text can't be put into the cell; null if nothing is wrong yet.
  final String? errorText;

  /// Puts the text into the cell and closes the editor, as a press outside does.
  final VoidCallback submit;

  /// Closes the editor and leaves the cell as it was, as Escape does.
  final VoidCallback cancel;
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
  /// heading lies over others, and [WidgetState.scrolledUnder] as in its cells
  /// ([RawDataGridCell.states]).
  final Set<WidgetState> states;
}

/// A table of thousands of rows, each [rowExtent] high, that scrolls down under
/// its headings and sideways. For some dozens of rows there is [RawDataTable].
///
/// Give it a height. A press on a heading sorts, and people change the columns
/// as in [RawTableColumns]. The arrow keys go from cell to cell, Shift or a
/// dragging mouse selects several, and Ctrl+C copies them
/// ([RawDataGridController.copy]). For a menu, put it in a `RawContextMenu`: the
/// cell under it is selected first.
///
/// With [onRowsChanged] people change the columns that have `withValue`, by
/// typing and by pasting from a spreadsheet.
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
    this.rangeBuilder,
    this.handleBuilder,
    this.onRowsChanged,
    this.onLeftOut,
    this.editorBuilder,
    this.focusNode,
    this.autofocus = false,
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
  /// A right click on a heading asks for it, as does a finger that holds one
  /// without moving it, Shift+F10 or the menu key on the heading with the
  /// keyboard, and a screen reader. Null: there is none.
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

  /// Draws a frame round the selected cells, over them, also when it is only
  /// one. [WidgetState.focused] is in the states while the grid has the keyboard.
  /// Null draws nothing: then the cells show it with their own states.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  rangeBuilder;

  /// Draws what a finger drags to select more cells, such as a dot. After a tap
  /// it stands at the first corner of the selected cells and at the last. Null:
  /// a finger selects one cell at a time.
  final WidgetBuilder? handleBuilder;

  /// Called with the rows that people have changed: one for a word they typed,
  /// hundreds for what they pasted or emptied at once. Keep each `after` in the
  /// place of its `before` and give the controller the new rows
  /// ([RawDataGridController.rows]), which needs a `rowKey` for it.
  ///
  /// To take a call back, put each `before` there again. An action for
  /// [UndoTextIntent] in an [Actions] around the grid is called for Ctrl+Z, while
  /// no cell is edited.
  ///
  /// People change the columns with `withValue`. A letter writes over a cell, and
  /// Enter, F2, a double click or a second tap opens it with what is in it. Enter
  /// puts it there and goes down, Tab goes to the next cell that can be changed,
  /// and Escape leaves it as it was. Command+Enter, or Ctrl+Enter, puts it into
  /// all selected cells. Null: the grid is only to read.
  final ValueChanged<List<RawDataGridChange<R>>>? onRowsChanged;

  /// Called with how many values didn't fit in what people pasted: words in a
  /// column with numbers, or more rows than there are. Tell them, such as in a
  /// toast. Null: the grid tells only a screen reader.
  final ValueChanged<int>? onLeftOut;

  /// Draws the cell while people change it, as large as the cell or higher. Null
  /// shows only the text.
  final Widget Function(BuildContext context, RawDataGridEditor<R> editor)?
  editorBuilder;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the grid takes the keyboard when it appears.
  final bool autofocus;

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
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('rangeBuilder', rangeBuilder),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder?>.has('handleBuilder', handleBuilder),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<List<RawDataGridChange<R>>>?>.has(
          'onRowsChanged',
          onRowsChanged,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onLeftOut', onLeftOut))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawDataGridEditor<R> editor)?
        >.has('editorBuilder', editorBuilder),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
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
    for (final column in widget.controller.columns) column._placed(_grown),
  ];

  // How much larger than usual the text is.
  double _grown = 1;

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
  bool scrolls(int i) => switch (model.zoneOf(i)) {
    < 0 => !(_grid?.pins.start ?? true),
    > 0 => !(_grid?.pins.end ?? true),
    _ => true,
  };

  @override
  RawTableLayout get layout => widget.layout;

  @override
  ValueChanged<RawTableLayout>? get onLayoutChanged => widget.onLayoutChanged;

  @override
  bool get moveAfterHold => widget.moveAfterHold;

  @override
  bool get pointersAsk => true;

  @override
  RawMotion get motion => widget.motion;

  @override
  ScrollController get sideways => _along;

  @override
  void initState() {
    super.initState();
    _listen(widget.controller);
    _down.addListener(_hover);
    _along.addListener(_slid);
    model.orders.addListener(_ordered);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final grown = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (grown == _grown) return;
    _grown = grown;
    _syncColumns();
  }

  @override
  void didUpdateWidget(RawDataGrid<R> old) {
    super.didUpdateWidget(old);
    if (widget.controller != old.controller) {
      _unlisten(old.controller);
      _listen(widget.controller);
    }
    _syncColumns();
  }

  void _syncColumns() {
    final before = columns;
    columns = _places;
    syncColumns(before);
  }

  @override
  void dispose() {
    _unlisten(widget.controller);
    _speech?.cancel();
    _hold?.cancel();
    _stopDrawing();
    model.orders.removeListener(_ordered);
    _down.dispose();
    _along.dispose();
    for (final node in _headings.values) {
      node.dispose();
    }
    super.dispose();
    _delegate.dispose();
    _hovered.dispose();
    _under.dispose();
    _chosen.dispose();
    _keyboard.dispose();
    _byFinger.dispose();
    _edit.dispose();
    _text.dispose();
    _ownFocus?.dispose();
  }

  void _changed() => setState(_chose);

  // Whether columns have scrolled away under the pinned ones at either side.
  final _under = ValueNotifier((start: false, end: false));

  void _slid() {
    if (!_along.hasClients) return;
    final ScrollPosition(:pixels, :maxScrollExtent) = _along.position;
    final pins = _grid?.pins ?? (start: false, end: false);
    _under.value = (
      start: pins.start && pixels > .5,
      end: pins.end && pixels < maxScrollExtent - .5,
    );
  }

  // Whether the column [i] is the one that others scroll away under.
  bool _isOver(int i) => switch (model.zoneOf(i)) {
    < 0 =>
      _under.value.start &&
          i == model.order.lastWhere((i) => model.zoneOf(i) < 0),
    > 0 =>
      _under.value.end &&
          i == model.order.firstWhere((i) => model.zoneOf(i) > 0),
    _ => false,
  };

  // The selected cells, with the places of their columns.
  final _chosen = ValueNotifier<GridRange?>(null);
  // Whether the grid has the keyboard, and whether a finger selected last.
  final _keyboard = ValueNotifier(false), _byFinger = ValueNotifier(false);

  void _listen(RawDataGridController<R> to) {
    to
      .._grid = this
      ..addListener(_changed)
      ..range.addListener(_chose);
    _ordered();
    _chose();
  }

  void _unlisten(RawDataGridController<R> from) {
    if (from._grid == this) from._grid = null;
    from
      ..removeListener(_changed)
      ..range.removeListener(_chose);
  }

  void _ordered() {
    final controller = widget.controller,
        ids = [for (final i in model.order) model.columns[i].id];
    // While it builds, those who listen to the range can't be told.
    if (controller.range.value == null ||
        SchedulerBinding.instance.schedulerPhase !=
            SchedulerPhase.persistentCallbacks) {
      controller._show(ids);
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ordered();
      });
    }
  }

  void _chose() {
    final controller = widget.controller, range = controller.range.value;
    if (_edit.value case final edit?
        when range?.column != edit.column ||
            controller._keys.first != edit.row) {
      // Its row is gone, or the app selected another cell.
      _write('');
      _edit.value = null;
    }
    if (range?.row != _chosen.value?.row ||
        range != null && _placeOf(range.column) != _chosen.value?.column) {
      _passing = false;
    }
    _chosen.value = range == null
        ? null
        : (
            row: range.row,
            column: _placeOf(range.column),
            first: range.firstRow,
            last: range.lastRow,
            columns: range.columns.map(_placeOf).toSet(),
            isEdited: _edit.value != null,
          );
  }

  int _placeOf(String id) =>
      widget.controller.columns.indexWhere((column) => column.id == id);

  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'RawDataGrid'));

  void _focused(bool focused) {
    _keyboard.value = focused;
    _said = null;
    if (!focused) return;
    final controller = widget.controller;
    if (controller.range.value == null && controller.rowCount > 0) {
      controller.selectCell(_grid?.firstSeen ?? 0, controller._ids.first);
    }
    // A mouse is over the cell, which mustn't move away under it.
    if (!_drawing) _reveal();
    _say();
  }

  // Shows the cell with the keyboard.
  void _reveal() {
    if (_chosen.value case final range?) {
      _grid?.showCell(range.row, range.column);
    }
  }

  static bool get _apple => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is KeyDownEvent) _pasting = _undoing = false;
    final controller = widget.controller;
    if (event is KeyUpEvent || controller.range.value == null) {
      return KeyEventResult.ignored;
    }
    if (_edit.value != null) {
      if (_editKey(event) case final result?) return result;
    } else if (widget.onRowsChanged != null) {
      if (_changeKey(event) case final result?) return result;
    }
    final range = controller.range.value!;
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final shift = keys.isShiftPressed,
        control = keys.isControlPressed,
        meta = keys.isMetaPressed,
        command = _apple ? meta : control;
    if (keys.isAltPressed) return KeyEventResult.ignored;
    final ids = controller._ids,
        first = (row: 0, column: ids.first),
        last = (row: controller.rowCount - 1, column: ids.last);

    KeyEventResult select(_Place from, _Place to) {
      controller._select(from: from, to: to);
      _moved(event);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.space && !meta && shift != control) {
      return shift
          ? select(
              (row: range.firstRow, column: first.column),
              (row: range.lastRow, column: last.column),
            )
          : select(
              (row: first.row, column: range.columns.first),
              (row: last.row, column: range.columns.last),
            );
    }
    if (_apple ? control : meta) return KeyEventResult.ignored;
    if (command && !shift && key == LogicalKeyboardKey.keyA) {
      return select(first, last);
    }
    if (command && !shift && key == LogicalKeyboardKey.keyC) {
      if (event is KeyDownEvent) unawaited(_copy());
      return KeyEventResult.handled;
    }

    final from = shift
        ? controller._to
        : (row: range.row, column: range.column);
    final x = ids.indexOf(from.column),
        y = from.row,
        right = ids.length - 1,
        page = _grid?.rowsSeen ?? 1,
        forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    if (key == LogicalKeyboardKey.arrowUp && y == 0 && !shift && !command) {
      _focusHeading(_placeOf(from.column));
      return KeyEventResult.handled;
    }
    (int, int)? along(int by) =>
        (command ? (by < 0 ? 0 : right) : (x + by).clamp(0, right), y);
    final to = switch (key) {
      LogicalKeyboardKey.arrowLeft => along(-forward),
      LogicalKeyboardKey.arrowRight => along(forward),
      LogicalKeyboardKey.arrowUp => (x, command ? 0 : y - 1),
      LogicalKeyboardKey.arrowDown => (x, command ? last.row : y + 1),
      LogicalKeyboardKey.home => (0, command ? 0 : y),
      LogicalKeyboardKey.end => (right, command ? last.row : y),
      LogicalKeyboardKey.pageUp when !command => (x, y - page),
      LogicalKeyboardKey.pageDown when !command => (x, y + page),
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    final column = ids[to.$1], row = to.$2.clamp(0, last.row);
    controller.selectCell(row, column, extend: shift);
    if (shift) {
      // The far end of whole rows isn't where people are.
      _grid?.reveal(
        row: row == y ? null : row,
        column: to.$1 == x ? null : _placeOf(column),
      );
    } else {
      _reveal();
    }
    _moved(event);
    return KeyEventResult.handled;
  }

  void _moved(KeyEvent event) {
    _byFinger.value = false;
    _say(held: event is KeyRepeatEvent);
  }

  // What a key does to the cells. Null: nothing.
  KeyEventResult? _changeKey(KeyEvent event) {
    final range = widget.controller.range.value!,
        column = widget.controller.columns[_placeOf(range.column)];
    final keys = HardwareKeyboard.instance, isDown = event is KeyDownEvent;
    final shift = keys.isShiftPressed,
        command = _apple ? keys.isMetaPressed : keys.isControlPressed;
    if (keys.isAltPressed ||
        (_apple ? keys.isControlPressed : keys.isMetaPressed)) {
      return null;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.enter ||
              LogicalKeyboardKey.numpadEnter ||
              LogicalKeyboardKey.f2
          when !command && !shift:
        if (isDown && !_open()) return null;
      case LogicalKeyboardKey.space
          when !command && !shift && column._isYesNo && _canChange(column):
        if (isDown) _turn();
      case LogicalKeyboardKey.delete || LogicalKeyboardKey.backspace
          when !command && !shift:
        if (isDown) _clear();
      case LogicalKeyboardKey.tab when _passing && !command:
        return _next(shift ? -1 : 1) ? KeyEventResult.handled : null;
      case LogicalKeyboardKey.keyX when command && !shift:
        if (isDown) unawaited(_cut());
      case LogicalKeyboardKey.keyV when command:
        if (!isDown) return KeyEventResult.handled;
        if (kIsWeb) {
          // The browser writes it into the field: then nobody is asked whether
          // the app may read what they copied.
          _pasting = true;
          return KeyEventResult.skipRemainingHandlers;
        }
        unawaited(_pasteCopied());
      case LogicalKeyboardKey.keyZ || LogicalKeyboardKey.keyY when command:
        // The app may take back a change. Otherwise the field would, which has
        // had other texts.
        _undoing = true;
        return null;
      default:
        return null;
    }
    return KeyEventResult.handled;
  }

  // What a key does in the editor. Null: the text was put, and the key goes on
  // from cell to cell.
  KeyEventResult? _editKey(KeyEvent event) {
    // An input method has the key first.
    if (_text.value.isComposingRangeValid) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance, isDown = event is KeyDownEvent;
    final shift = keys.isShiftPressed,
        alt = keys.isAltPressed,
        command = _apple ? keys.isMetaPressed : keys.isControlPressed,
        isPlain = !alt && !keys.isMetaPressed && !keys.isControlPressed;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        if (!isDown) return KeyEventResult.handled;
        if (alt) {
          final TextEditingValue(:text, :selection) = _text.value;
          _written = text.replaceRange(selection.start, selection.end, '\n');
          _text.value = TextEditingValue(
            text: _written,
            selection: TextSelection.collapsed(offset: selection.start + 1),
          );
        } else if (command) {
          if (_submit(all: true)) _sayAgain();
        } else {
          _byFinger.value = false;
          _enter(up: shift);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.tab when isPlain:
        return !_submit() || _next(shift ? -1 : 1)
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
      case LogicalKeyboardKey.escape:
        if (isDown) _cancel();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft ||
              LogicalKeyboardKey.arrowRight ||
              LogicalKeyboardKey.arrowUp ||
              LogicalKeyboardKey.arrowDown
          when isPlain && !shift && _edit.value!.before == null:
        return _submit() ? null : KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  // What is edited, in the cell with the keyboard.
  final _edit = ValueNotifier<_Edit?>(null);
  // Whether the browser is about to paste, or to take back a change.
  bool _pasting = false, _undoing = false;
  // Whether Tab goes on to the next cell, from a yes or no that it came to.
  bool _passing = false;

  bool _canChange(RawDataGridColumn<R> column) =>
      widget.onRowsChanged != null && column.isEditable;

  // The text as the grid left it.
  String _written = '';

  void _write(String text, {bool isSelected = false}) {
    _written = text;
    _shown.value = _text.value = TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: isSelected ? 0 : text.length,
        extentOffset: text.length,
      ),
    );
  }

  late TextEditingController _text = _newText();

  // The one the field was built with last. Who types faster than that types into
  // this one.
  late TextEditingController _shown = _text;

  TextEditingController _newText() {
    final made = TextEditingController.fromValue(
      const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
    );
    return made..addListener(() {
      if (made == _text) {
        _typed();
      } else {
        // The field has the one before until it is built again.
        _text.value = made.value;
      }
    });
  }

  // A new text for the next cell: undo would bring back what this one had.
  void _renew() {
    final old = _text;
    _write('');
    _text = _newText();
    SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  // Whether people have emptied the field since they opened the cell.
  bool _wasEmpty = false;

  // The field has the keyboard also while nothing is edited: what is typed then
  // opens the editor, in which an input method goes on composing.
  void _typed() {
    final text = _text.text, before = _written;
    if (text == before) return;
    _written = text;
    if (_edit.value case final edit?) {
      _wasEmpty = _wasEmpty || text.isEmpty;
      // A line that the browser writes, or the keys on the screen, is Enter: an
      // input method had the key first.
      final line = _text.selection.end - 1;
      if (line >= 0 &&
          text.startsWith('\n', line) &&
          text.replaceRange(line, line + 1, '') == before) {
        _write(before);
        _enter();
      } else if (edit.errorText != null) {
        _edit.value = _Edit(
          row: edit.row,
          column: edit.column,
          before: edit.before,
        );
      }
    } else if (!_undoing &&
        (_pasting || text.length > 1 && text.contains(RegExp('[\t\r\n]')))) {
      _pasting = false;
      _write('');
      _paste(text);
    } else if (_undoing || text == '\n' || !_open(typed: true)) {
      _write('');
    }
  }

  // Opens the cell with the keyboard; false if people can't change it.
  bool _open({bool typed = false, bool selectsAll = false}) {
    final controller = widget.controller, range = controller.range.value;
    if (range == null) return false;
    final column = controller.columns[_placeOf(range.column)];
    if (!_canChange(column) || typed && column._isYesNo) return false;
    if (column._isYesNo) {
      _turn();
      return true;
    }
    _reveal();
    final before = typed
        ? null
        : column._plainOf(controller.rowAt(range.row), context);
    if (before != null) _write(before, isSelected: selectsAll);
    _wasEmpty = false;
    _edit.value = _Edit(
      row: controller._keys.first,
      column: range.column,
      before: before,
    );
    _chose();
    return true;
  }

  // Puts what was typed into the cell, or with [all] into every selected one, and
  // closes the editor. False if it can't be there: then the editor says why.
  bool _submit({bool all = false}) {
    final edit = _edit.value;
    if (edit == null) return true;
    final controller = widget.controller, range = controller.range.value!;
    final row = controller.rowAt(range.row),
        column = controller.columns[_placeOf(edit.column)],
        text = _text.text;
    var after = row;
    if (all || text != edit.before) {
      try {
        after = column._put(row, text, context);
      } on FormatException catch (error) {
        _edit.value = _Edit(
          row: edit.row,
          column: edit.column,
          before: edit.before,
          errorText: error.message,
        );
        rawAnnounce(context, error.message);
        return false;
      }
    }
    _close();
    if (all) {
      _changeAll((row, column, _, _) => column._put(row, text, context));
    } else if (!identical(after, row)) {
      _send([RawDataGridChange(before: row, after: after)]);
    }
    return true;
  }

  void _close() {
    _renew();
    _edit.value = null;
    _chose();
  }

  void _cancel() {
    _close();
    _sayAgain();
  }

  void _enter({bool up = false}) {
    if (!_submit()) return;
    final controller = widget.controller, range = controller.range.value!;
    final to = range.row + (up ? -1 : 1);
    if (to >= 0 && to < controller.rowCount) {
      controller.selectCell(to, range.column);
      _reveal();
    }
    _sayAgain();
  }

  // Opens the next cell that can be changed, or the one before; false if there is
  // none.
  bool _next(int by) {
    final controller = widget.controller,
        ids = controller._ids,
        range = controller.range.value!;
    final all = controller.rowCount * ids.length;
    var at = range.row * ids.length + ids.indexOf(range.column) + by;
    while (at >= 0 && at < all) {
      final id = ids[at % ids.length],
          column = controller.columns[_placeOf(id)];
      if (_canChange(column)) {
        controller.selectCell(at ~/ ids.length, id);
        _reveal();
        column._isYesNo ? _passing = true : _open(selectsAll: true);
        _sayAgain();
        return true;
      }
      at += by;
    }
    return false;
  }

  // Edits from a menu or a button, which had the keyboard.
  void _edits() {
    if (_edit.value != null) return;
    _focus.requestFocus();
    _open();
  }

  // Turns a yes or no over, and the others that are selected to the same.
  void _turn() {
    final controller = widget.controller, range = controller.range.value!;
    final now = controller.columns[_placeOf(range.column)].valueOf!(
      controller.rowAt(range.row),
    );
    _changeAll(
      (row, column, _, _) =>
          column._isYesNo ? column._change(row, now != true, context) : row,
    );
    _sayAgain();
  }

  void _clear() {
    if (_edit.value != null) return;
    _changeAll((row, column, _, _) => column._put(row, '', context));
    _sayAgain();
  }

  Future<void> _cut() async {
    await _copy();
    if (mounted) _clear();
  }

  Future<void> _pasteCopied() async {
    final copied = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || _edit.value != null) return;
    if (copied?.text case final text? when text.isNotEmpty) _paste(text);
  }

  void _paste(String text) {
    final controller = widget.controller, range = controller.range.value;
    if (range == null || widget.onRowsChanged == null) return;
    final cells = readCells(text);
    if (cells case [[final only]]) {
      _changeAll((row, column, _, _) => column._put(row, only, context));
    } else {
      final ids = controller._ids,
          start = ids.indexOf(range.columns.first),
          rows = math.min(cells.length, controller.rowCount - range.firstRow),
          wide = cells.fold(0, (most, line) => math.max(most, line.length)),
          columns = math.min(wide, ids.length - start);
      final first = (row: range.firstRow, column: ids[start]);
      controller._select(
        at: first,
        from: first,
        to: (row: first.row + rows - 1, column: ids[start + columns - 1]),
      );
      _changeAll(
        (row, column, y, x) =>
            x < cells[y].length ? column._put(row, cells[y][x], context) : row,
        beyond: [
          for (final (y, line) in cells.indexed)
            for (final (x, cell) in line.indexed)
              if (cell.isNotEmpty && (y >= rows || x >= columns)) cell,
        ].length,
      );
    }
    _sayAgain();
  }

  // Changes the selected cells at once: [change] gets each row, as the cells
  // before have left it, and the place in the range. It tells how many values
  // couldn't be put, with those that were [beyond] the last row or column.
  void _changeAll(
    R Function(R row, RawDataGridColumn<R> column, int y, int x) change, {
    int beyond = 0,
  }) {
    final controller = widget.controller, range = controller.range.value;
    if (range == null) return;
    final columns = [
      for (final id in range.columns) controller.columns[_placeOf(id)],
    ];
    final changes = <RawDataGridChange<R>>[];
    var left = beyond;
    for (var y = 0; y <= range.lastRow - range.firstRow; y++) {
      final before = controller.rowAt(range.firstRow + y);
      var after = before;
      for (final (x, column) in columns.indexed) {
        if (!_canChange(column)) continue;
        try {
          after = change(after, column, y, x);
        } on FormatException {
          left++;
        }
      }
      if (!identical(after, before)) {
        changes.add(RawDataGridChange(before: before, after: after));
      }
    }
    _send(changes);
    if (left == 0) return;
    if (widget.onLeftOut case final tell?) return tell(left);
    rawAnnounce(
      context,
      RawWidgetsLocalizations.of(context).valuesLeftOutLabel(left),
    );
  }

  void _send(List<RawDataGridChange<R>> changes) {
    if (changes.isEmpty) return;
    widget.controller._hold([for (final change in changes) change.before]);
    widget.onRowsChanged!(changes);
  }

  // The rows that were changed go to their places, once no mouse is drawing. The
  // one with the keyboard stays where it is on the screen.
  void _settle() {
    if (_drawing) return;
    final controller = widget.controller, before = controller.range.value?.row;
    controller._settle();
    final after = controller.range.value?.row;
    if (before == null || after == null || !_down.hasClients) return;
    final ScrollPosition(:pixels, :minScrollExtent, :maxScrollExtent) =
        _down.position;
    _down.jumpTo(
      clampDouble(
        pixels + (after - before) * widget.rowExtent,
        minScrollExtent,
        maxScrollExtent,
      ),
    );
  }

  // Where a finger came down outside of the editor.
  Offset? _outside;

  void _pressedOutside(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse) {
      // Not for the press that opened it.
      if (event.pointer != _opener) _submit();
    } else {
      _outside = event.position;
    }
  }

  // A finger that scrolls leaves the editor open.
  void _liftedOutside(PointerUpEvent event) {
    if (_outside case final at?
        when (event.position - at).distance < kTouchSlop) {
      _submit();
    }
    _outside = null;
  }

  // Of the headings, by their columns. Tab passes them over: Up goes to them.
  final _headings = <String, FocusNode>{};

  FocusNode _headingOf(String id) =>
      _headings[id] ??= FocusNode(debugLabel: 'RawDataGrid heading');

  void _focusHeading(int i) {
    _grid
      ?..kept = i
      ..reveal(column: i);
    _headingOf(model.columns[i].id).requestFocus();
  }

  KeyEventResult _headingKey(int i, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final order = model.order,
        at = order.indexOf(i),
        forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        widget.controller.rowCount > 0) {
      _ask((row: _grid?.firstSeen ?? 0, column: i));
      return KeyEventResult.handled;
    }
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => at - forward,
      LogicalKeyboardKey.arrowRight => at + forward,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => order.length - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _focusHeading(order[to.clamp(0, order.length - 1)]);
    return KeyEventResult.handled;
  }

  // Whether a pointer draws the range, where it is, and what scrolls for it.
  bool _drawing = false;
  Offset _pointer = Offset.zero;
  List<EdgeScroll> _edges = const [];
  // A finger that stays where it came down opens a menu.
  Timer? _hold;
  Offset _down0 = Offset.zero;

  // The last press of a mouse, for a double click.
  (({int row, int column}), Duration)? _pressed;
  int? _opener;

  void _pointerDown(PointerDownEvent event) {
    final at = _grid?.globalToLocal(event.position);
    if (at == null || _edit.value != null && _grid!.isOnField(at)) return;
    final cell = _grid!.cellAt(at);
    if (cell == null) return;
    if (event.kind != PointerDeviceKind.mouse) {
      _down0 = event.position;
      _hold = Timer(kLongPressTimeout, () => _ask(cell));
    } else if (event.buttons == kSecondaryButton ||
        _apple && HardwareKeyboard.instance.isControlPressed) {
      _ask(cell);
    } else if (event.buttons == kPrimaryButton) {
      _byFinger.value = false;
      final isTwice = switch (_pressed) {
        (final last, final then) =>
          last == cell && event.timeStamp - then < kDoubleTapTimeout,
        null => false,
      };
      _pressed = (cell, event.timeStamp);
      // A check box in the cell has turned twice by then.
      final column = widget.controller.columns[cell.column];
      if (isTwice && !column._isYesNo && _submit() && _open()) {
        _opener = event.pointer;
        return;
      }
      _startDrawing(EdgePull.marks);
      _press(cell);
    }
  }

  void _pointerMove(PointerMoveEvent event) {
    if (event.kind == PointerDeviceKind.mouse) {
      _mouseAt(event.position);
      _draw(event.position);
    } else if ((event.position - _down0).distance > kTouchSlop) {
      _hold?.cancel();
    }
  }

  void _pointerUp(PointerEvent event) {
    _hold?.cancel();
    if (event.kind != PointerDeviceKind.mouse || !_drawing) return;
    _stopDrawing();
    final controller = widget.controller;
    if (controller._held case final held?
        when !held.contains(controller._keys.first)) {
      _settle();
    }
    if (controller.range.value?.cellCount == 1) _reveal();
  }

  // With [opens], as with a finger, a press on the cell with the keyboard opens
  // it.
  void _press(({int row, int column}) cell, {bool opens = false}) {
    if (!_submit()) return;
    final controller = widget.controller, id = model.columns[cell.column].id;
    final range = controller.range.value;
    if (opens &&
        _focus.hasFocus &&
        range?.cellCount == 1 &&
        range!.contains(cell.row, id) &&
        _open()) {
      return;
    }
    controller.selectCell(
      cell.row,
      id,
      extend: HardwareKeyboard.instance.isShiftPressed,
    );
    _takeKeyboard();
  }

  void _takeKeyboard() {
    _focus.hasFocus ? _say() : _focus.requestFocus();
    KeepsBrowserFocus.again();
  }

  // Goes to a cell, unless it is one of several that are selected. False if what
  // was typed elsewhere can't be put there.
  bool _ask(({int row, int column}) cell) {
    if (!_submit()) return false;
    final controller = widget.controller, id = model.columns[cell.column].id;
    if (!(controller.range.value?.contains(cell.row, id) ?? false)) {
      controller.selectCell(cell.row, id);
    }
    _takeKeyboard();
    return true;
  }

  void _startDrawing(EdgePull pull) {
    _drawing = true;
    _edges = [
      for (final axis in Axis.values)
        EdgeScroll(
          Scrollable.of(_view.currentContext!, axis: axis),
          pull: pull,
          held: () => _drawing,
          onScrolled: _extend,
        ),
    ];
  }

  void _stopDrawing() {
    _drawing = false;
    for (final edge in _edges) {
      edge.stop();
    }
    _edges = const [];
  }

  void _draw(Offset at) {
    if (!_drawing) return;
    _pointer = at;
    for (final edge in _edges) {
      edge.follow(at);
    }
    _extend();
  }

  // Up to the cell under the pointer.
  void _extend() {
    final cell = _grid?.cellNearest(_grid!.globalToLocal(_pointer));
    if (cell == null || !_drawing) return;
    widget.controller.selectCell(
      cell.row,
      model.columns[cell.column].id,
      extend: true,
    );
  }

  // A finger took the corner of the range, and the opposite one stays.
  void _takeCorner({required bool first}) {
    final range = widget.controller.range.value!;
    final corners = (
      (row: range.firstRow, column: range.columns.first),
      (row: range.lastRow, column: range.columns.last),
    );
    first
        ? widget.controller._select(from: corners.$2, to: corners.$1)
        : widget.controller._select(from: corners.$1, to: corners.$2);
    _startDrawing(EdgePull.chooses);
  }

  Future<void> _copy() async {
    final controller = widget.controller, range = controller.range.value;
    if (range == null) return;
    final columns = [
      for (final id in range.columns) controller.columns[_placeOf(id)],
    ];
    final lines = [
      for (var i = range.firstRow; i <= range.lastRow; i++)
        [
          for (final column in columns)
            column._copyOf(controller.rowAt(i), context),
        ].join('\t'),
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    rawAnnounce(context, RawWidgetsLocalizations.of(context).copiedLabel);
  }

  // The cell that a screen reader has heard of last, and what waits until a key
  // that is held is let go.
  _Place? _said;
  Timer? _speech;

  // Where people are, with what the cell says by now: an app may take a moment to
  // give the new rows.
  void _sayAgain() {
    _said = null;
    _speech?.cancel();
    if (!SemanticsBinding.instance.semanticsEnabled) return;
    _speech = Timer(const Duration(milliseconds: 100), _say);
  }

  // The keyboard stays in one field, so a reader has to be told where people go:
  // what is another than before.
  void _say({bool held = false}) {
    _speech?.cancel();
    if (!SemanticsBinding.instance.semanticsEnabled) return;
    if (held) {
      _speech = Timer(const Duration(milliseconds: 200), _say);
      return;
    }
    final controller = widget.controller, range = controller.range.value;
    if (range == null) return;
    final before = _said,
        many = range.cellCount > 1,
        at = many ? controller._to : (row: range.row, column: range.column);
    if (at == before && !many) return;
    _said = at;
    final words = RawWidgetsLocalizations.of(context);
    String say(String id) {
      final column = controller.columns[_placeOf(id)],
          text = column.textOf(controller.rowAt(at.row), context);
      return text.isEmpty ? words.emptyValueLabel : text;
    }

    final name = controller._ids.first, otherRow = at.row != before?.row;
    rawAnnounce(
      context,
      [
        if (otherRow && at.column != name) say(name),
        if (at.column != before?.column)
          controller.columns[_placeOf(at.column)].label,
        say(at.column),
        if (otherRow) words.positionLabel(at.row + 1, controller.rowCount),
        if (many) words.selectedRowCountTitle(range.cellCount),
      ].join(words.listSeparator),
    );
  }

  // The field goes into the editor and out of it, and keeps the keyboard.
  final _fieldKey = GlobalKey();

  // What has the keyboard: a field that isn't seen, in the cell where people
  // are. Screen readers in a browser leave the arrows to a field, and keep them
  // for themselves in a table.
  Widget _field() => ExcludeFocus(
    excluding: widget.controller.rowCount == 0,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      onFocusChange: _focused,
      child: ValueListenableBuilder(
        valueListenable: _edit,
        builder: (context, edit, _) {
          final controller = widget.controller,
              field = _Field(key: _fieldKey, grid: this);
          if (edit == null) {
            return ExcludeSemantics(
              excluding: _touch,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: field,
                ),
              ),
            );
          }
          final index = controller.range.value!.row;
          return widget.editorBuilder?.call(
                context,
                RawDataGridEditor(
                  row: controller.rowAt(index),
                  index: index,
                  column: controller.columns[_placeOf(edit.column)],
                  field: field,
                  controller: _text,
                  errorText: edit.errorText,
                  submit: _submit,
                  cancel: _cancel,
                ),
              ) ??
              field;
        },
      ),
    ),
  );

  // Whether typing takes the keys on the screen, which come only to edit.
  static bool get _touch => switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => true,
    _ => false,
  };

  Widget? _extra(int x) => switch (x) {
    GridExtra.field => _field(),
    GridExtra.frame when widget.rangeBuilder != null => ExcludeSemantics(
      child: IgnorePointer(
        child: ValueListenableBuilder(
          valueListenable: _keyboard,
          builder: (context, keyboard, _) => widget.rangeBuilder!(context, {
            if (keyboard) WidgetState.focused,
          }),
        ),
      ),
    ),
    GridExtra.firstHandle ||
    GridExtra.lastHandle when widget.handleBuilder != null => ExcludeSemantics(
      child: ListenableBuilder(
        listenable: Listenable.merge([_byFinger, _edit]),
        builder: (context, _) => _byFinger.value && _edit.value == null
            ? _Handle(grid: this, first: x == GridExtra.firstHandle)
            : const SizedBox.shrink(),
      ),
    ),
    _ => null,
  };

  // The rows go on under a mouse that stands still.
  void _mouseAt(Offset position) {
    _mouse = _grid?.globalToLocal(position);
    _hover();
  }

  void _hover() => _hovered.value = switch (_mouse) {
    null => null,
    final at => _grid?.rowAt(at),
  };

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        rtl = Directionality.of(context) == TextDirection.rtl;
    assert(
      widget.onRowsChanged == null || controller._isKeyed,
      'Give the controller a rowKey, for the grid to know a row again once it '
      'was changed.',
    );
    return ColumnScope(
      state: this,
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            _bars(
              MouseRegion(
                onHover: (event) {
                  if (event.kind == PointerDeviceKind.touch) return;
                  _mouseAt(event.position);
                },
                onExit: (_) {
                  _mouse = null;
                  _hover();
                },
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (_) {
                    _slid();
                    return false;
                  },
                  child: _gestures(
                    GridScrollView(
                      viewportKey: _view,
                      verticalDetails: ScrollableDetails.vertical(
                        controller: _down,
                      ),
                      horizontalDetails: ScrollableDetails.horizontal(
                        controller: _along,
                        reverse: rtl,
                      ),
                      columns: model,
                      rowCount: controller.rowCount,
                      rowExtent: widget.rowExtent,
                      headingExtent: widget.headingExtent,
                      semanticLabel: widget.semanticLabel,
                      range: _chosen,
                      delegate: _delegate..refresh(),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(child: cursorOverAll()),
          ],
        ),
      ),
    );
  }

  // The scroll bars that the app has elsewhere, which Flutter leaves out round
  // what scrolls both ways. The one at the side begins under the headings.
  Widget _bars(Widget child) {
    final media = MediaQuery.of(context),
        behavior = ScrollConfiguration.of(context),
        rtl = Directionality.of(context) == TextDirection.rtl;
    return MediaQuery(
      data: media.copyWith(padding: EdgeInsets.only(top: widget.headingExtent)),
      child: behavior.buildScrollbar(
        context,
        behavior.buildScrollbar(
          context,
          MediaQuery(data: media, child: child),
          ScrollableDetails.horizontal(controller: _along, reverse: rtl),
        ),
        ScrollableDetails.vertical(controller: _down),
      ),
    );
  }

  Widget _gestures(Widget child) => Listener(
    onPointerDown: _pointerDown,
    onPointerMove: _pointerMove,
    onPointerUp: _pointerUp,
    onPointerCancel: _pointerUp,
    child: RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        // A mouse selects as it goes down, a finger once it hasn't scrolled.
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              () => TapGestureRecognizer(
                supportedDevices: {...PointerDeviceKind.values}
                  ..remove(PointerDeviceKind.mouse),
              ),
              (tap) => tap
                ..onTapUp = (up) {
                  final cell = _grid?.cellAt(
                    _grid!.globalToLocal(up.globalPosition),
                  );
                  if (cell == null) return;
                  _byFinger.value = true;
                  _press(cell, opens: true);
                },
            ),
      },
      child: child,
    ),
  );

  late final _delegate = GridDelegate(_part);

  Widget? _part(BuildContext context, ChildVicinity at) {
    final ChildVicinity(xIndex: x, yIndex: y) = at;
    if (x >= GridExtra.field) return _extra(x);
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
    // Without rows the first one is all that Tab can reach.
    final node = _headingOf(column.id)
      ..skipTraversal = controller.rowCount > 0 || i != model.order.first;
    Widget heading(BuildContext context, Set<WidgetState> states) =>
        ListenableBuilder(
          listenable: Listenable.merge([movingId, _under, model.orders]),
          builder: (context, _) => widget.headingBuilder(
            context,
            RawDataGridHeading(
              column: column,
              sort: sort,
              states: {
                ...states,
                if (movingId.value == column.id) WidgetState.dragged,
                if (_isOver(i)) WidgetState.scrolledUnder,
              },
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: (_, event) => _headingKey(i, event),
          onFocusChange: (focused) {
            final grid = _grid;
            if (focused) {
              grid?.kept = i;
            } else if (grid?.kept == i) {
              grid?.kept = null;
            }
          },
          child: ColumnHeading(
            table: this,
            index: i,
            onChooseColumns: widget.onChooseColumns,
            child: column.sortable
                ? RawButton(
                    focusNode: node,
                    onPressed: () => controller.sort(column.id),
                    semanticLabel: column.label,
                    semanticValue: sort == null
                        ? null
                        : RawWidgetsLocalizations.of(context)
                              .dataTableSortedHint(sort),
                    excludeSemantics: true,
                    builder: (context, states, _) => heading(context, states),
                  )
                : Focus(
                    focusNode: node,
                    child: ListenableBuilder(
                      listenable: node,
                      builder: (context, _) => heading(context, {
                        if (node.hasFocus) WidgetState.focused,
                      }),
                    ),
                  ),
          ),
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
  late bool _current = _isCurrent;

  RawDataGridColumn<R> get _column =>
      widget.grid.widget.controller.columns[widget.column];

  Set<WidgetState> get _now {
    final grid = widget.grid, range = grid._chosen.value;
    return {
      if (grid._hovered.value == widget.index) WidgetState.hovered,
      if (grid.movingId.value == _column.id) WidgetState.dragged,
      if (grid._isOver(widget.column)) WidgetState.scrolledUnder,
      if (grid._keyboard.value && _isCurrent) WidgetState.focused,
      if (grid.widget.controller.isSelected(widget.row) ||
          range != null &&
              (range.first != range.last || range.columns.length > 1) &&
              widget.index >= range.first &&
              widget.index <= range.last &&
              range.columns.contains(widget.column))
        WidgetState.selected,
    };
  }

  bool get _isCurrent {
    final range = widget.grid._chosen.value;
    return range?.row == widget.index && range?.column == widget.column;
  }

  late final _watched = Listenable.merge([
    widget.grid._hovered,
    widget.grid.movingId,
    widget.grid._under,
    widget.grid.model.orders,
    widget.grid._keyboard,
    widget.grid._chosen,
  ]);

  void _look() {
    final now = _now, current = _isCurrent;
    if (setEquals(now, _states) && current == _current) return;
    setState(() {
      _states = now;
      _current = current;
    });
  }

  @override
  void initState() {
    super.initState();
    _watched.addListener(_look);
  }

  @override
  void didUpdateWidget(_Cell<R> old) {
    super.didUpdateWidget(old);
    _states = _now;
    _current = _isCurrent;
  }

  @override
  void dispose() {
    _watched.removeListener(_look);
    super.dispose();
  }

  // A mouse has chosen the cell already, a finger and a screen reader have not.
  void _put(Object? value) {
    final grid = widget.grid;
    if (!grid._ask((row: widget.index, column: widget.column))) return;
    final before = grid.widget.controller.rowAt(widget.index),
        after = _column._change(before, value, context);
    if (identical(after, before)) return;
    grid._send([RawDataGridChange(before: before, after: after)]);
  }

  @override
  Widget build(BuildContext context) {
    final grid = widget.grid,
        place = (row: widget.index, column: widget.column),
        words = RawWidgetsLocalizations.of(context),
        canChange = grid._canChange(_column);
    return Semantics(
      selected: _states.contains(WidgetState.selected) || _current
          ? true
          : null,
      onTap: () => grid._press(place, opens: true),
      customSemanticsActions: {
        if (canChange)
          CustomSemanticsAction(label: words.editButtonLabel): () {
            grid
              .._ask(place)
              .._open();
          },
        CustomSemanticsAction(label: words.copyButtonLabel): () {
          grid._ask(place);
          unawaited(grid._copy());
        },
        if (canChange)
          CustomSemanticsAction(label: words.pasteButtonLabel): () {
            grid._ask(place);
            unawaited(grid._pasteCopied());
          },
      },
      child: grid.widget.cellBuilder(
        context,
        RawDataGridCell(
          row: widget.row,
          index: widget.index,
          column: _column,
          text: _column.textOf(widget.row, context),
          states: _states,
          onChanged: canChange ? _put : null,
        ),
      ),
    );
  }
}

// A cell that is open: the key of its row, and what it said before, which is null
// where a letter began to write over it.
@immutable
class _Edit {
  const _Edit({
    required this.row,
    required this.column,
    required this.before,
    this.errorText,
  });

  final Object row;
  final String column;
  final String? before, errorText;
}

// What has the keyboard, and what people type in.
class _Field<R extends Object> extends StatelessWidget {
  const _Field({super.key, required this.grid});

  final _RawDataGridState<R> grid;

  // Of the field's caret.
  static const double _cursorWidth = 2;

  @override
  Widget build(BuildContext context) {
    final edit = grid._edit.value, touch = _RawDataGridState._touch;
    final column = edit == null
        ? null
        : grid.widget.controller.columns[grid._placeOf(edit.column)];
    final numeric = column?.numeric ?? false;
    return Actions(
      actions: {
        UndoTextIntent: _UndoAction<UndoTextIntent>(grid),
        RedoTextIntent: _UndoAction<RedoTextIntent>(grid),
      },
      child: Semantics(
        label: column?.label ?? grid.widget.semanticLabel,
        // Left to right a number ends at the edge, as it did in the cell.
        child: CaretPastEdge(
          room: numeric && Directionality.of(context) == TextDirection.ltr
              ? _cursorWidth + 1
              : 0,
          child: RawTextField(
            controller: grid._shown = grid._text,
            focusNode: grid._focus,
            autofocus: grid.widget.autofocus,
            readOnly:
                grid.widget.onRowsChanged == null || touch && edit == null,
            showCursor: edit != null,
            contextMenuBuilder: edit == null
                ? null
                : RawTextField.defaultContextMenuBuilder,
            isError: edit?.errorText != null,
            keyboardType: touch ? column?._keyboard : null,
            // A browser writes the lines that are pasted only into such a field.
            maxLines: null,
            textAlign: numeric ? TextAlign.end : TextAlign.start,
            autocorrect: false,
            enableSuggestions: false,
            smartDashesType: SmartDashesType.disabled,
            smartQuotesType: SmartQuotesType.disabled,
            scrollPadding: EdgeInsets.zero,
            onTapOutside: grid._pressedOutside,
            onTapUpOutside: grid._liftedOutside,
            onEditingComplete: grid._enter,
          ),
        ),
      ),
    );
  }
}

// In a cell that is edited, of what was typed there. Else the app's, for the rows.
class _UndoAction<T extends Intent> extends Action<T> {
  _UndoAction(this.grid);

  final _RawDataGridState<Object> grid;

  Action<T>? get _action => grid._edit.value == null
      ? Actions.maybeFind<T>(grid.context)
      : callingAction;

  @override
  bool isEnabled(T intent) => _action?.isEnabled(intent) ?? false;

  @override
  Object? invoke(T intent) {
    final before = grid._edit.value?.before,
        text = grid._text.text,
        wasEmpty = grid._wasEmpty;
    final result = _action?.invoke(intent);
    if (before == null || T != UndoTextIntent) return result;
    // The field keeps its texts half a second late. Who types at once would go
    // back to an empty field, or nowhere.
    final now = grid._text.text;
    if (now == text || now.isEmpty && !wasEmpty) {
      grid
        .._write(before)
        .._wasEmpty = wasEmpty;
    }
    return result;
  }
}

// At a corner of the selected cells, for a finger.
class _Handle extends StatefulWidget {
  const _Handle({required this.grid, required this.first});

  final _RawDataGridState<Object> grid;
  final bool first;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> {
  // From the finger to the cell at the corner.
  Offset _way = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final _Handle(:grid, :first) = widget;
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        PanGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
              PanGestureRecognizer.new,
              (pan) => pan
                ..dragStartBehavior = DragStartBehavior.down
                // It is there to be dragged, in a grid that scrolls.
                ..gestureSettings = const DeviceGestureSettings(touchSlop: 1)
                ..onStart = (start) {
                  final box = context.findRenderObject()! as RenderBox,
                      left =
                          first ==
                          (Directionality.of(context) == TextDirection.ltr);
                  final corner = box.size.center(
                    Offset(left ? 9 : -9, first ? 9 : -9),
                  );
                  _way = box.localToGlobal(corner) - start.globalPosition;
                  grid._takeCorner(first: first);
                }
                ..onUpdate = ((move) => grid._draw(move.globalPosition + _way))
                ..onEnd = ((_) => grid._stopDrawing())
                ..onCancel = grid._stopDrawing,
            ),
      },
      child: Center(child: grid.widget.handleBuilder!(context)),
    );
  }
}
