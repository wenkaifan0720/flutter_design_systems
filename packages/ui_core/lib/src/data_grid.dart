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

import 'data_grid_loading.dart';
import 'data_table.dart';
import 'filter.dart' show RawFilterWords;
import 'internal/announce.dart';
import 'internal/browser_focus.dart';
import 'internal/caret_past_edge.dart';
import 'internal/cell_reason.dart';
import 'internal/cell_text.dart';
import 'internal/column_handling.dart';
import 'internal/dates.dart';
import 'internal/decimal.dart' show decimalsOf;
import 'internal/edge_scroll.dart';
import 'internal/grid_loads.dart';
import 'internal/grid_saves.dart';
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
       hasTotal = false,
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
       hasTotal = false,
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
    this.hasTotal = false,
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
    this.hasTotal = false,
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
       hasTotal = false,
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
       hasTotal = false,
       _isYesNo = true,
       super(
         sortKey: sortable
             ? ((row) => _Last(switch (valueOf(row)) {
                 null => null,
                 final yes => yes ? 1 : 0,
               }))
             : null,
       );

  /// A column at the start with a check box in each row that selects it, and one
  /// in its heading for all rows. Its width is [RawDataGrid.selectionExtent].
  ///
  /// The selected rows are [RawDataGridController.selectedRows]. Space and Enter
  /// turn the check boxes of all selected cells over. With Shift a press selects
  /// all rows from the last one that was pressed.
  ///
  /// In a [RawDataGridController.lazy] there is none in the heading, as few of the
  /// rows are there: put "Select all 12,400" beside the grid, and keep that answer
  /// with the query for the server.
  const RawDataGridColumn.selection({super.id = 'selection'})
    : _textOf = _nothing,
      valueOf = null,
      width = null,
      minWidth = 0,
      maxWidth = double.infinity,
      pinned = RawDataGridPin.start,
      resizable = false,
      movable = false,
      hideable = false,
      startsHidden = false,
      _write = null,
      _copy = null,
      _plain = null,
      _read = null,
      _with = null,
      _withValue = null,
      hasTotal = false,
      _isYesNo = false,
      super(label: '');

  static String _nothing(Object _) => '';

  /// Whether its check boxes select rows: a [RawDataGridColumn.selection].
  bool get selectsRows => _textOf == _nothing;

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width. Where all would fit if they were a little
  /// narrower, those of text and of boxes are, by 12 at most and never below
  /// their [minWidth]. Larger text makes it wider, as it does [minWidth] and
  /// [maxWidth].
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

  /// Whether it is added up, in the line of each group and in one at the bottom
  /// of the grid. Amounts in several currencies are added up apart. In a tree the rows
  /// at the top are, as each stands for what is in it.
  final bool hasTotal;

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

  // The row [onto] with what [from] has in this column.
  R _carry(R onto, R from) {
    if (_sharedOf(onto) == _sharedOf(from)) return onto;
    if (_with case final withValue?) return withValue(onto, valueOf!(from));
    return _withValue!(onto, _textOf?.call(from) ?? '${valueOf!(from) ?? ''}');
  }

  String _copyOf(R row, BuildContext context) =>
      switch ((_copy, valueOf?.call(row))) {
        (final copy?, final value?) => copy(value, context),
        _ => textOf(row, context),
      };

  // What the rows of a group share: a day, for dates.
  Object? _sharedOf(R row) => switch (valueOf) {
    null => _textOf!(row),
    final valueOf => switch (valueOf(row)) {
      final DateTime day => dateOnly(day),
      '' => null,
      final value => value,
    },
  };

  // What the rows have together: a number, or an amount in each currency. Null if
  // no row has a value.
  Object? _totalOf(List<R> rows) {
    num? sum;
    final amounts = <String, RawMoney>{};
    for (final row in rows) {
      switch (valueOf!(row)) {
        case final num value:
          sum = (sum ?? 0) + value;
        case final RawMoney amount:
          amounts.update(
            amount.currency,
            (sum) => RawMoney(sum.minorUnits + amount.minorUnits, sum.currency),
            ifAbsent: () => amount,
          );
      }
    }
    return sum ??
        (amounts.isEmpty
            ? null
            : (amounts.values.toList()
                ..sort((a, b) => a.currency.compareTo(b.currency))));
  }

  String _totalText(
    Object? total,
    BuildContext context, {
    bool copies = false,
  }) => switch (total) {
    null => '',
    final List<RawMoney> amounts => [
      for (final amount in amounts) _write!(amount, context),
    ].join(RawWidgetsLocalizations.of(context).listSeparator),
    _ => (copies ? _copy! : _write!)(total, context),
  };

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
  RawTableColumn _placed(double grown, double selectionExtent) => selectsRows
      ? RawTableColumn(
          id: id,
          label: '',
          width: selectionExtent,
          minWidth: selectionExtent,
          maxWidth: selectionExtent,
          resizable: false,
          movable: false,
          hideable: false,
        )
      : RawTableColumn(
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

// A line of the grid: a row; a group of rows, that are the same in the column
// [by]; without a column, the totals of all rows; or a row that isn't there yet.
class _Line<R extends Object> {
  _Line(
    this.key, {
    this.row,
    this.rows = const [],
    this.by,
    this.parent,
    this.position = 0,
    this.count = 0,
  }) : depth = parent == null ? 0 : parent.depth + 1,
       group = null,
       _sums = null;

  // One that a server has, with what its rows add up to.
  _Line.loaded(
    this.key, {
    this.row,
    this.by,
    this.group,
    this._sums,
    this.depth = 0,
  }) : rows = const [],
       parent = null,
       position = 0,
       count = 0,
       holds = (group?.rowCount ?? 0) > 0;

  final Object key;
  final R? row;
  final List<R> rows;
  final RawDataGridColumn<R>? by;
  final _Line<R>? parent;
  final int depth;
  final RawDataGridGroup? group;
  final Map<String, Object?>? _sums;
  // Where a row of a tree stands among the [count] beside it, from 0.
  final int position, count;
  // Whether there are lines in it.
  bool holds = false;

  // Whether it stands for a row that isn't there yet.
  bool get waits => GridLoads.isAbsent(key);

  int get rowCount => group?.rowCount ?? rows.length;

  // Whether it sums others up.
  bool get sumsUp => row == null && !waits;

  late final _totals = <String, Object?>{};

  Object? totalOf(RawDataGridColumn<R> column) => !column.hasTotal
      ? null
      : _sums == null
      ? _totals.putIfAbsent(column.id, () => column._totalOf(rows))
      : switch (_sums[column.id]) {
          final RawMoney amount => [amount],
          final Iterable<Object?> amounts => [...amounts.cast<RawMoney>()],
          final sum => sum,
        };

  // The same line, with the rows as they are by now.
  _Line<R> withRows(Map<Object, R> now, Object Function(R row) keyOf) => _Line(
    key,
    row: now[key],
    rows: [for (final row in rows) now[keyOf(row)]!],
    by: by,
    parent: parent,
    position: position,
    count: count,
  )..holds = holds;
}

// The key of the line with all totals.
enum _Foot { foot }

// The lines of a grid, by their places.
abstract class _Lines<R extends Object> {
  int get length;

  _Line<R> operator [](int index);

  // Where the line with [key] is; null if it isn't there.
  int? placeOf(Object? key);

  // Whether the last line has the totals.
  bool get hasFoot;
}

// Those of rows that are all there.
class _ListedLines<R extends Object> extends _Lines<R> {
  _ListedLines(this._lines);

  final List<_Line<R>> _lines;
  late final _places = {for (final (i, line) in _lines.indexed) line.key: i};

  @override
  int get length => _lines.length;

  @override
  _Line<R> operator [](int index) => _lines[index];

  @override
  int? placeOf(Object? key) => _places[key];

  @override
  bool get hasFoot => _lines.lastOrNull?.key == _Foot.foot;
}

// Those of rows that are loaded as people come to them.
class _LoadedLines<R extends Object> extends _Lines<R> {
  _LoadedLines(this._loads, this._saves, this._columnOf);

  final GridLoads<R> _loads;
  final GridSaves<R>? _saves;
  final RawDataGridColumn<R> Function(String id) _columnOf;

  @override
  int get length => _loads.length;

  @override
  _Line<R> operator [](int index) {
    if (hasFoot && index == length - 1) {
      return _Line.loaded(_Foot.foot, sums: _loads.totals);
    }
    final (:key, :item, :by, :depth) = _loads.lineAt(index);
    return switch (item) {
      null => _Line.loaded(key, depth: depth),
      final RawDataGridGroup group => _Line.loaded(
        key,
        by: _columnOf(by!),
        group: group,
        sums: group.totals,
        depth: depth,
      ),
      _ => _Line.loaded(
        key,
        row: _saves?.shown(item as R) ?? item as R,
        depth: depth,
      ),
    };
  }

  @override
  int? placeOf(Object? key) =>
      key == _Foot.foot && hasFoot ? length - 1 : _loads.placeOf(key);

  @override
  bool get hasFoot => _loads.hasFoot;
}

/// Holds the rows of a [RawDataGrid], and how they are filtered, sorted, grouped
/// and selected. You create it and dispose it. For more rows than an app would
/// load at once there is [RawDataGridController.lazy].
///
/// ```dart
/// RawDataGridController<Uri>(
///   rows: servers,
///   groupBy: const ['scheme'],
///   columns: [
///     RawDataGridColumn.text(
///       id: 'host',
///       label: 'Host',
///       valueOf: (server) => server.host,
///     ),
///     RawDataGridColumn.text(
///       id: 'scheme',
///       label: 'Scheme',
///       valueOf: (server) => server.scheme,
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
    this._groupBy = const [],
  }) : _keyOf = rowKey ?? ((row) => row),
       _isKeyed = rowKey != null,
       _roots = const [],
       _childrenOf = null;

  /// A grid of things that hold others, such as projects and their tasks: those
  /// at the top are [roots], and [childrenOf] gives what is in one. They are
  /// closed at first ([expandAll]), and sorted among those beside them. A
  /// [filter] keeps a row with what it is in.
  RawDataGridController.tree({
    required List<R> roots,
    required Iterable<R> Function(R row) childrenOf,
    required List<RawDataGridColumn<R>> super.columns,
    super.rowKey,
    bool Function(R row, String query)? filter,
    super.cycleToUnsorted,
  }) : _keyOf = rowKey ?? ((row) => row),
       _isKeyed = rowKey != null,
       _roots = List.unmodifiable(roots),
       _childrenOf = childrenOf,
       _groupBy = const [],
       super(
         rows: _withChildren(roots, childrenOf),
         filter: filter == null
             ? null
             : (row, query) => _keeps(row, query, filter, childrenOf),
       );

  /// A grid of rows that a server or a database has: [load] is called for some of
  /// them, [rowsPerLoad] at a time, as people come to them, sort or search.
  ///
  /// ```dart
  /// RawDataGridController<Uri>.lazy(
  ///   rowKey: (server) => server,
  ///   load: (request) async {
  ///     final (:servers, :total) = await findServers(
  ///       request.query,
  ///       from: request.first,
  ///       count: request.count,
  ///       sortBy: request.sortColumn,
  ///       descending: request.sortDirection == RawSortDirection.descending,
  ///     );
  ///     return RawDataGridResponse(rows: servers, rowCount: total);
  ///   },
  ///   save: (changes) async {
  ///     final refused = await saveServers([
  ///       for (final change in changes) change.after,
  ///     ]);
  ///     return RawDataGridSaved(refused: refused);
  ///   },
  ///   columns: columns,
  /// )
  /// ```
  ///
  /// If [load] throws, [RawDataGrid.failureBuilder] is in the place of these rows,
  /// and the grid asks again when people come back to them.
  ///
  /// With [save] people change the rows, in columns with a `withValue`. What the
  /// server refuses goes back and is marked ([RawDataGridCell.errorText]).
  ///
  /// With [groupBy] the server makes the groups: the grid asks for these first
  /// ([RawDataGridRequest.groupColumn]), and for what is in one once people open it.
  RawDataGridController.lazy({
    required FutureOr<RawDataGridResponse<R>> Function(
      RawDataGridRequest<R> request,
    )
    load,
    FutureOr<RawDataGridSaved<R>> Function(List<RawDataGridChange<R>> changes)?
    save,
    required Object Function(R row) super.rowKey,
    required List<RawDataGridColumn<R>> super.columns,
    int rowsPerLoad = 100,
    super.cycleToUnsorted,
    this._groupBy = const [],
  }) : _keyOf = rowKey,
       _isKeyed = true,
       _roots = const [],
       _childrenOf = null,
       super(rows: const []) {
    final loads = _loads = GridLoads(
      load: (first, count, after, within) => load(
        RawDataGridRequest(
          first: first,
          count: count,
          after: after,
          query: query,
          sortColumn: sortColumn,
          sortDirection: sortDirection,
          groupColumn: _groupBy.elementAtOrNull(within.length),
          group: {
            for (final (i, group) in within.indexed) _groupBy[i]: group.value,
          },
        ),
      ),
      keyOf: _keyOf,
      perPart: rowsPerLoad,
      groupBy: _groupBy,
      changed: _loaded,
    );
    if (save == null) return;
    _saves = GridSaves(
      save: (changes) {
        ({List<R> rows, Map<Object, String> refused}) read(
          RawDataGridSaved<R> answer,
        ) => (rows: answer.rows, refused: answer.refused);
        final answer = save([
          for (final (:before, :after) in changes)
            RawDataGridChange(before: before, after: after),
        ]);
        return answer is Future<RawDataGridSaved<R>>
            ? answer.then(read)
            : read(answer);
      },
      keyOf: _keyOf,
      columnsOf: (a, b) => {
        for (final column in columns)
          if (column.isEditable && column._sharedOf(a) != column._sharedOf(b))
            column.id,
      },
      carry: (onto, from, ids) =>
          [for (final id in ids) _columnOf(id)]
              .fold(onto, (row, column) => column._carry(row, from)),
      loaded: loads.rowOf,
      replace: loads.replace,
      changed: _loaded,
      saved: _haveChanged,
      tell: (refused) => _grid?._wereRefused(refused),
    );
  }

  GridLoads<R>? _loads;
  GridSaves<R>? _saves;

  /// Whether it saves what people change: a [RawDataGridController.lazy] with a
  /// `save`.
  bool get savesChanges => _saves != null;

  final Object Function(R row) _keyOf;
  final bool _isKeyed;
  final Iterable<R> Function(R row)? _childrenOf;

  // Whether a row of a tree matches, or anything in it.
  static bool _keeps<R>(
    R row,
    String query,
    bool Function(R row, String query) filter,
    Iterable<R> Function(R row) childrenOf,
  ) =>
      filter(row, query) ||
      childrenOf(row).any((child) => _keeps(child, query, filter, childrenOf));

  static List<R> _withChildren<R>(
    Iterable<R> roots,
    Iterable<R> Function(R row) childrenOf,
  ) {
    final rows = <R>[];
    void add(R row) {
      rows.add(row);
      childrenOf(row).forEach(add);
    }

    roots.forEach(add);
    return rows;
  }

  @override
  List<RawDataGridColumn<R>> get columns =>
      super.columns as List<RawDataGridColumn<R>>;

  RawDataGridColumn<R> _columnOf(String id) => columns.firstWhere(
    (column) => column.id == id,
    orElse: () => throw ArgumentError('The grid has no column "$id".'),
  );

  /// What stands at the top of a [RawDataGridController.tree]. Give it new ones
  /// when something in them has changed; [rows] has them all.
  List<R> get roots => _roots;
  List<R> _roots;
  set roots(List<R> roots) {
    _roots = List.unmodifiable(roots);
    _replace(_withChildren(roots, _childrenOf!));
  }

  /// The ids of the columns whose values make groups, such as the client and, in
  /// each group, the project. A line with the value stands over the rows that
  /// share it, open at first, with the sums of the columns that have a total
  /// ([RawDataGridColumn.hasTotal]). In a [RawDataGridController.lazy] they are closed
  /// at first ([expandAll]), and the server gives their order and their sums.
  ///
  /// The groups stand as the first of each does in [rows], unless the grid is
  /// sorted by that column or by one with a total. They keep their places when
  /// people change a cell.
  List<String> get groupBy => _groupBy;
  List<String> _groupBy;
  set groupBy(List<String> groupBy) {
    assert(_childrenOf == null, 'A tree has no groups.');
    if (listEquals(groupBy, _groupBy)) return;
    _groupBy = List.unmodifiable(groupBy);
    _letGo();
    _startOver();
    notifyListeners();
  }

  /// How many lines the grid shows: rows, the groups they are in, and the one
  /// with the totals. [filteredRows] has the rows alone. In a
  /// [RawDataGridController.lazy] these are all there are, as far as the answers
  /// have said; before the first one it is a guess, and [rows] is empty.
  int get rowCount => _lines.length;

  /// The row in the line at [index]; null in that of a group and in the totals, and
  /// where it isn't loaded yet.
  R? rowAt(int index) => _lines[index].row;

  /// The rows in the order of the grid, with those in closed groups and in closed
  /// rows of a tree, and without those that are filtered out.
  @override
  List<R> get filteredRows {
    if (_loads != null) return rows;
    if (_held == null && _childrenOf == null && _groupBy.isEmpty) {
      return super.filteredRows;
    }
    _arrange();
    return _ordered ??= List.unmodifiable([for (final line in _all) ?line.row]);
  }

  // All lines and those that are seen, from the rows in [_arranged].
  List<_Line<R>> _all = const [];
  _Lines<R>? _open;
  List<R>? _arranged, _ordered;

  _Lines<R> get _lines {
    if (_loads case final loads?) {
      return _open ??= _LoadedLines(loads, _saves, _columnOf);
    }
    _arrange();
    if (_open case final open?) return open;
    final lines = <_Line<R>>[];
    int? closed;
    for (final line in _all) {
      if (closed != null && line.depth > closed) continue;
      closed = line.holds && !_isOpen(line) ? line.depth : null;
      lines.add(line);
    }
    return _open = _ListedLines(lines);
  }

  void _arrange() {
    final rows = super.filteredRows;
    if (identical(rows, _arranged)) return;
    final all = <_Line<R>>[];
    if (_held != null && _arranged != null) {
      final now = {for (final row in this.rows) _keyOf(row): row};
      all.addAll([for (final line in _all) line.withRows(now, _keyOf)]);
    } else if (_childrenOf case final childrenOf?) {
      _grow(all, childrenOf, rows);
    } else {
      _group(all, rows);
    }
    _all = all;
    _arranged = rows;
    _open = _ordered = null;
  }

  // A row of a tree, and under it what it holds.
  void _grow(
    List<_Line<R>> all,
    Iterable<R> Function(R row) childrenOf,
    List<R> rows,
  ) {
    final places = {for (final (i, row) in rows.indexed) _keyOf(row): i};
    void add(Iterable<R> beside, _Line<R>? parent) {
      final shown = [
        for (final row in beside)
          if (places.containsKey(_keyOf(row))) row,
      ]..sort((a, b) => places[_keyOf(a)]!.compareTo(places[_keyOf(b)]!));
      for (final (i, row) in shown.indexed) {
        final line = _Line(
          _keyOf(row),
          row: row,
          parent: parent,
          position: i,
          count: shown.length,
        );
        all.add(line);
        final before = all.length;
        add(childrenOf(row), line);
        line.holds = all.length > before;
      }
    }

    add(_roots, null);
    _sumUp(all, [
      for (final line in all)
        if (line.depth == 0) line.row!,
    ]);
  }

  void _group(List<_Line<R>> all, List<R> rows) {
    final by = [for (final id in _groupBy) _columnOf(id)];
    // Where each row is before it is sorted, which the groups keep.
    final places = by.isEmpty || sortColumn == null
        ? null
        : {for (final (i, row) in this.rows.indexed) _keyOf(row): i};
    final sorted = sortColumn == null ? null : _columnOf(sortColumn!),
        sign = sortDirection == RawSortDirection.ascending ? 1 : -1;
    void add(List<R> rows, _Line<R>? parent) {
      final depth = parent == null ? 0 : parent.depth + 1;
      if (depth == by.length) {
        all.addAll([
          for (final row in rows) _Line(_keyOf(row), row: row, parent: parent),
        ]);
        return;
      }
      final column = by[depth], parts = <Object?, List<R>>{};
      for (final row in rows) {
        (parts[column._sharedOf(row)] ??= []).add(row);
      }
      final groups = [
        for (final MapEntry(key: value, value: rows) in parts.entries)
          _Line(
            (parent?.key, column.id, value),
            rows: rows,
            by: column,
            parent: parent,
          )..holds = true,
      ];
      if (sorted != null && sorted.hasTotal) {
        final totals = {
          for (final group in groups) group: _Last(_orderOf(group, sorted)),
        };
        mergeSort(
          groups,
          compare: (a, b) => totals[a]!.compareTo(totals[b]!) * sign,
        );
      } else if (places != null && sorted != column) {
        final first = {
          for (final group in groups)
            group: group.rows.fold(
              places.length,
              (first, row) => math.min(first, places[_keyOf(row)]!),
            ),
        };
        groups.sort((a, b) => first[a]!.compareTo(first[b]!));
      }
      if (_places.isNotEmpty &&
          sorted != column &&
          !(sorted?.hasTotal ?? false)) {
        int placeOf(_Line<R> group) => _places[group.key] ?? _places.length;
        mergeSort(groups, compare: (a, b) => placeOf(a).compareTo(placeOf(b)));
      }
      for (final group in groups) {
        all.add(group);
        add(group.rows, group);
      }
    }

    add(rows, null);
    _sumUp(all, rows);
  }

  static Comparable<Object?>? _orderOf<R extends Object>(
    _Line<R> group,
    RawDataGridColumn<R> column,
  ) => switch (group.totalOf(column)) {
    final num sum => sum,
    [final RawMoney amount, ...] => _Amount(amount),
    _ => null,
  };

  void _sumUp(List<_Line<R>> all, List<R> rows) {
    if (rows.isNotEmpty && columns.any((column) => column.hasTotal)) {
      all.add(_Line(_Foot.foot, rows: rows));
    }
  }

  // The groups that people closed, by the keys of their lines; and while the grid
  // is filtered, when all that is left is open at first, what they closed there.
  final _closed = <Object>{}, _closedHere = <Object>{};

  bool _isOpen(_Line<R> line) => _loads != null
      ? _loads!.isOpen(line.key)
      : query.isNotEmpty
      ? !_closedHere.contains(line.key)
      : line.row == null
      ? !_closed.contains(line.key)
      : isExpanded(line.row!);

  void _toggle(_Line<R> line) {
    if (_loads case final loads?) {
      loads.toggle(line.key);
      return _loaded();
    }
    final row = line.row;
    if (row != null && query.isEmpty) return toggleExpanded(row);
    final closed = query.isEmpty ? _closed : _closedHere;
    if (!closed.remove(line.key)) closed.add(line.key);
    _open = null;
    notifyListeners();
  }

  /// Opens a row of a tree, or closes it.
  @override
  void toggleExpanded(R row) {
    _open = null;
    super.toggleExpanded(row);
  }

  /// Opens every group, and every row of a tree.
  @override
  void expandAll() {
    if (_loads case final loads?) {
      loads.openAll(isOpen: true);
      return _loaded();
    }
    _closed.clear();
    _closedHere.clear();
    _open = null;
    super.expandAll();
  }

  /// Closes every group, and every row of a tree.
  @override
  void collapseAll() {
    if (_loads case final loads?) {
      loads.openAll(isOpen: false);
      return _loaded();
    }
    _arrange();
    final keys = [
      for (final line in _all)
        if (line.holds) line.key,
    ];
    _closed.addAll(keys);
    if (query.isNotEmpty) _closedHere.addAll(keys);
    _open = null;
    super.collapseAll();
  }

  /// The selected cells, with the one that has the keyboard; null until people
  /// come to the grid. Listen to this, such as to add their values up: this
  /// controller's own listeners aren't called for them.
  ///
  /// Whole rows are selected apart from them, with [toggle].
  ValueListenable<RawDataGridRange?> get range => _range;
  final _range = ValueNotifier<RawDataGridRange?>(null);

  // The corners of the range. Shift moves the second one.
  _Place _from = (row: 0, column: ''), _to = (row: 0, column: '');
  // The lines that the range is in, and the keys of the one with the keyboard
  // and of those at the corners.
  _Lines<R>? _seen;
  List<Object> _keys = const [];
  // The keys of the groups that it is in, where a server has the rows.
  List<Object> _groups = const [];
  // The columns as the grid shows them.
  late List<String> _ids = [for (final column in columns) column.id];

  List<String> _withText(List<String> ids) => [
    for (final id in ids)
      if (!_columnOf(id).selectsRows) id,
  ];

  // The first one that says something: what a row is called.
  String get _named => _withText(_ids).firstOrNull ?? _ids.first;
  _RawDataGridState<R>? _grid;

  /// Selects the cell of [column] in the line at [row]. With [extend], as with
  /// Shift, it selects all from the one with the keyboard to this one.
  void selectCell(int row, String column, {bool extend = false}) {
    RangeError.checkValidIndex(row, null, 'row', rowCount);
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
  Future<void> cut() async => _grid?._copy(cuts: true);

  /// Puts what was copied in a spreadsheet or in a grid into the cells, from the
  /// first one that is selected, as Ctrl+V does. A single value goes into all
  /// that are selected. A browser may ask people whether your app may read what
  /// they copied; it doesn't ask for Ctrl+V.
  Future<void> paste() async => _grid?._pasteCopied();

  /// Empties the selected cells that can be changed, as Delete does.
  void clear() => _grid?._clear();

  // While the keyboard is in a row that was just changed, all lines stay where
  // they are: sorted or grouped anew, or filtered out, it would be gone from
  // under it. The keys of those rows.
  Set<Object>? _held;

  void _hold(Iterable<R> changed) {
    if (_loads != null) return;
    if (sortColumn == null && query.isEmpty && _groupBy.isEmpty) return;
    _arrange();
    (_held ??= {}).addAll(changed.map(_keyOf));
    _places = {
      for (final (i, line) in _all.indexed)
        if (line.by != null) line.key: i,
    };
  }

  // Where the groups were when a cell was changed. Without it a change in the
  // first row of a group could move all of the group.
  Map<Object, int> _places = const {};

  void _letGo({bool keepsPlaces = false}) {
    _held = null;
    _arranged = null;
    if (!keepsPlaces) _places = const {};
  }

  /// All rows; in a [RawDataGridController.lazy] those that are loaded.
  @override
  List<R> get rows => switch (_loads?.rows) {
    null => super.rows,
    final rows => [for (final row in rows) _saves?.shown(row) ?? row],
  };

  @override
  set rows(List<R> rows) {
    assert(_childrenOf == null, 'Give a tree its new roots.');
    assert(_loads == null, 'The rows are loaded: reload them.');
    _replace(rows);
  }

  /// Loads the rows of a [RawDataGridController.lazy] anew, such as after somebody
  /// has added one. Those on the screen stay until the new ones come, and people
  /// stay where they are. With [fromTop] they see the first ones: after a filter of
  /// your own has changed, which [query] doesn't know of.
  void reload({bool fromTop = false}) {
    assert(_loads != null, 'Only a lazy controller loads its rows.');
    fromTop ? _startOver() : _loads?.again();
  }

  /// Loads and saves again what couldn't be in a [RawDataGridController.lazy], such as
  /// when the connection is back. What the server refused stays with people.
  void retry() {
    _loads?.retry();
    _saves?.retry();
  }

  /// Puts [rows] in the places of those with the same keys, such as when somebody else
  /// has changed them. What people are typing stays, and so does what isn't saved yet.
  void update(Iterable<R> rows) {
    if (_loads case final loads?) {
      final changes = [
        for (final row in rows)
          if (loads.rowOf(_keyOf(row)) case final before?)
            (before: before, after: row),
      ];
      rows.forEach(loads.replace);
      _haveChanged(changes);
      return _loaded();
    }
    assert(_childrenOf == null, 'Give a tree its new roots.');
    final now = {for (final row in rows) _keyOf(row): row};
    _replace([for (final row in this.rows) now[_keyOf(row)] ?? row]);
  }

  /// Shows and saves [changes] in a [RawDataGridController.lazy] with a `save`, such as
  /// to undo what [RawDataGrid.onRowsChanged] was called with, which isn't called for
  /// these.
  void change(Iterable<RawDataGridChange<R>> changes) {
    assert(_saves != null, 'Only a lazy controller with a save saves changes.');
    _saves?.change([
      for (final RawDataGridChange(:before, :after) in changes)
        (before: before, after: after),
    ]);
  }

  // Rows that a server has are others now: what they add up to is too, and one may
  // belong in another group. It goes there once the keyboard has left it.
  void _haveChanged(List<GridChange<R>> changes) {
    final loads = _loads!, groups = [for (final id in _groupBy) _columnOf(id)];
    final moved = {
      for (final (:before, :after) in changes)
        if (groups.any(
          (column) => column._sharedOf(before) != column._sharedOf(after),
        ))
          _keyOf(after),
    };
    if (moved.isEmpty) return loads.sumAgain();
    if (_range.value != null && moved.contains(_keys.first)) {
      (_held ??= {}).add(_keys.first);
    } else {
      loads.again();
    }
  }

  // Other rows, or in another order.
  void _startOver({bool waits = false}) {
    final loads = _loads;
    if (loads == null) return;
    _open = null;
    loads.startOver(waits: waits, groupBy: _groupBy);
    if (_range.value case final range? when rowCount > 0) {
      selectCell(0, range.column);
    }
    _grid?._toTop();
  }

  bool _tells = false;

  // Tells it to those who listen, after the frame if it is built just now: an
  // answer may come at once.
  void _loaded() {
    if (_grid?._begins != true &&
        SchedulerBinding.instance.schedulerPhase !=
            SchedulerPhase.persistentCallbacks) {
      return notifyListeners();
    }
    if (_tells) return;
    _tells = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _tells = false;
      if (!_isDisposed) notifyListeners();
    });
  }

  bool _isDisposed = false;

  static const _onlyLoaded =
      'Only some of the rows are loaded. Act on all of them where they are, with '
      'the same query.';

  @override
  void selectAll() {
    assert(_loads == null, _onlyLoaded);
    super.selectAll();
  }

  @override
  void togglePage() {
    assert(_loads == null, _onlyLoaded);
    super.togglePage();
  }

  void _replace(List<R> rows) {
    if (_held != null) {
      final keys = {for (final row in rows) _keyOf(row)};
      if (rows.length != this.rows.length ||
          !this.rows.every((row) => keys.contains(_keyOf(row)))) {
        _letGo();
      }
    }
    super.rows = rows;
  }

  @override
  set query(String query) {
    if (query != this.query) {
      _letGo();
      _closedHere.clear();
      super.query = query;
      _startOver(waits: true);
    }
  }

  @override
  void sort(String id) {
    _letGo();
    final before = (sortColumn, sortDirection);
    super.sort(id);
    if ((sortColumn, sortDirection) != before) _startOver();
  }

  @override
  void sortBy(
    String? id, [
    RawSortDirection direction = RawSortDirection.ascending,
  ]) {
    _letGo();
    super.sortBy(id, direction);
    _startOver();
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
    final lines = _seen = _lines;
    _keys = [
      for (final row in [there.row, from.row, to.row])
        _loads?.keyToCome(row) ?? lines[row].key,
    ];
    _groups = _loads?.groupsAt(there.row) ?? const [];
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
    _letGo(keepsPlaces: true);
    _loads?.again();
    notifyListeners();
  }

  // The keyboard stays with its line when the lines change.
  void _follow() {
    final range = _range.value;
    final before = _seen, lines = _lines;
    if (range == null) _grid?._shift(_loads?.takeShift() ?? 0);
    if (range == null || identical(lines, before) && _loads == null) return;
    _seen = lines;
    if (lines.length == 0) {
      _range.value = null;
      return;
    }
    if (_loads != null) return _followLoaded(range, lines);
    bool still(int row, Object key) =>
        row < lines.length && lines[row].key == key;
    if (still(range.row, _keys[0]) &&
        still(_from.row, _keys[1]) &&
        still(_to.row, _keys[2])) {
      return;
    }
    // Or with the one that it is in, which was closed.
    _Line<R>? line = before?[range.row];
    while (line != null && lines.placeOf(line.key) == null) {
      line = line.parent;
    }
    selectCell(
      lines.placeOf(line?.key) ?? math.min(range.row, lines.length - 1),
      range.column,
    );
  }

  // Rows come where there were none, and others where rows are loaded anew. The
  // cells stay with the row that has the keyboard.
  void _followLoaded(RawDataGridRange range, _Lines<R> lines) {
    final loads = _loads!, end = lines.length - 1;
    // What people see stays where it is, best with the keyboard in it.
    final shift = loads.takeShift(), isSeen = _grid?._sees(range.row) ?? false;
    void go(int by) => _grid?._shift(isSeen ? by : shift);
    final there = lines.placeOf(_keys.first),
        // Or with the group that it is in, which was closed.
        group = there == null
            ? _groups.map(lines.placeOf).nonNulls.firstOrNull
            : null;
    if (group != null) {
      go(group - range.row);
      return selectCell(group, range.column);
    }
    final by = (there ?? math.min(range.row, end)) - range.row;
    _Place moved(_Place place) =>
        (row: (place.row + by).clamp(0, end), column: place.column);
    final at = moved((row: range.row, column: range.column)),
        from = moved(_from),
        to = moved(_to);
    go(by);
    if (at.row != range.row || from != _from || to != _to) {
      _select(at: at, from: from, to: to);
    } else {
      _keys = [
        for (final row in [at.row, from.row, to.row])
          loads.keyToCome(row) ?? lines[row].key,
      ];
      _groups = loads.groupsAt(at.row);
    }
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
    _isDisposed = true;
    _loads?.dispose();
    _saves?.dispose();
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
    this.isRowSelected = false,
    this.errorText,
    this.onChanged,
    this.depth,
    this.isOpen = false,
    this.onToggle,
  });

  /// The row's data.
  final R row;

  /// The place of its line in the grid, from 0.
  final int index;

  /// The column.
  final RawDataGridColumn<R> column;

  /// What the cell says.
  final String text;

  /// The states: [WidgetState.hovered] while a mouse is over the row,
  /// [WidgetState.focused] in the cell with the keyboard, [WidgetState.selected]
  /// in a selected row and in each of several selected cells,
  /// [WidgetState.dragged] while the column is moved, when the cell lies over
  /// others, [WidgetState.scrolledUnder] in the pinned column that others
  /// scroll away under, for a line between them, and [WidgetState.error] with an
  /// [errorText].
  final Set<WidgetState> states;

  /// Whether its row is selected, as [RawDataGridController.toggle] does it. The
  /// [states] don't tell it from a selected cell.
  final bool isRowSelected;

  /// Why what people typed last isn't saved; null if nothing is wrong. Mark the cell,
  /// and put a tooltip with these words round what is in it: it also shows while the
  /// keyboard is in the cell or a finger has chosen it. The [text] is the old one.
  final String? errorText;

  /// Puts another value into the cell, for a check box or a switch in it: a
  /// [bool] in a column with yes or no. Null where people can't change it. Such a
  /// control takes no keyboard of its own, as Space turns it over from the cell.
  /// In a [RawDataGridColumn.selection] it selects the row.
  final ValueChanged<Object?>? onChanged;

  /// The value, for a cell that doesn't show its [text]: [isRowSelected] in a
  /// [RawDataGridColumn.selection].
  Object? get value =>
      column.selectsRows ? isRowSelected : column.valueOf?.call(row);

  /// How deep the row stands in a [RawDataGridController.tree], with 0 at the top.
  /// Draw the cell as much further in. Null in every column but the one that is
  /// shown first, and in a grid that isn't a tree.
  final int? depth;

  /// Whether what the row holds is shown under it.
  final bool isOpen;

  /// Opens the row, or closes it, for an arrow before the [text]. Null where
  /// [depth] is, and where the row holds nothing. Such a control takes no keyboard
  /// of its own, as Enter does the same from the cell.
  final VoidCallback? onToggle;
}

/// What a cell is drawn from in a row that isn't loaded
/// ([RawDataGridController.lazy]).
///
/// {@category Data display}
class RawDataGridPlaceholder<R extends Object> {
  /// Made by the grid.
  const RawDataGridPlaceholder({
    required this.index,
    required this.column,
    required this.states,
    required this.isLate,
  });

  /// The place of the row in the grid, from 0.
  final int index;

  /// The column.
  final RawDataGridColumn<R> column;

  /// The states, as in [RawDataGridCell.states].
  final Set<WidgetState> states;

  /// Whether rows take longer than a tenth of a second. Draw something that says
  /// so only then, such as a grey bar: where they come sooner it would flicker.
  /// Never true where the row couldn't be loaded.
  final bool isLate;
}

/// What a cell is drawn from in a line that sums rows up: that of a group
/// ([RawDataGridController.groupBy]), or the last one, with the totals of the
/// whole grid.
///
/// {@category Data display}
@immutable
class RawDataGridSummary<R extends Object> {
  /// Made by the grid.
  const RawDataGridSummary({
    required this.rows,
    required this.rowCount,
    required this.column,
    this.groupedBy,
    required this.label,
    required this.text,
    required this.states,
    this.depth = 0,
    this.isOpen = true,
    this.onToggle,
  });

  /// The rows of the group, or all rows. Empty in a [RawDataGridController.lazy], as
  /// few of them may be loaded.
  final List<R> rows;

  /// How many rows are in the group; 0 in the last line of such a controller.
  final int rowCount;

  /// The column of this cell.
  final RawDataGridColumn<R> column;

  /// The column whose value the rows of the group share; null in the last line.
  final RawDataGridColumn<R>? groupedBy;

  /// What the line is called, in its first cell: the value that the rows share, or
  /// "Total" in the app's language. Null in the others.
  ///
  /// That cell is as wide as the columns up to the next one with a total, or to
  /// where the pinned columns end.
  final String? label;

  /// The total of the [column]; empty in one without.
  final String text;

  /// The states, as in [RawDataGridCell.states].
  final Set<WidgetState> states;

  /// How many groups this one is in.
  final int depth;

  /// Whether the rows of the group are shown under it.
  final bool isOpen;

  /// Opens the group, or closes it, for the cell with the [label]. Null in the
  /// last line. Such a control takes no keyboard of its own, as Enter and Space do
  /// the same from the cell.
  final VoidCallback? onToggle;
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
    this.selection,
    this.onSelectAll,
  });

  /// The column.
  final RawDataGridColumn<R> column;

  /// How the grid is sorted by it; null when it isn't.
  final RawSortDirection? sort;

  /// The states; [WidgetState.dragged] while the column is moved, when the
  /// heading lies over others, and [WidgetState.scrolledUnder] as in its cells
  /// ([RawDataGridCell.states]).
  final Set<WidgetState> states;

  /// How many rows are selected, for a check box in place of the label: all, some or
  /// none. Null in a column with a label, and in a [RawDataGridController.lazy].
  final RawDataTableSelection? selection;

  /// Selects all rows, or none if all are, for that check box. Null where
  /// [selection] is, and without rows. Such a control takes no keyboard of its own.
  final VoidCallback? onSelectAll;
}

/// A table of thousands of rows, each [rowExtent] high, that scrolls down under
/// its headings and sideways. For some dozens of rows there is [RawDataTable].
///
/// Give it a height. A press on a heading sorts, and people change the columns
/// as in [RawTableColumns]. They select cells with the arrow keys, Shift or a
/// dragging mouse, and copy them. With [onRowsChanged] they type over them and
/// paste. In a `RawContextMenu` the cell under the menu is selected first.
///
/// For groups there is [RawDataGridController.groupBy], for things that hold
/// others [RawDataGridController.tree].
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
    this.selectionExtent = 48,
    required this.headingBuilder,
    required this.cellBuilder,
    this.summaryBuilder,
    this.placeholderBuilder,
    this.failureBuilder,
    this.emptyBuilder,
    this.rangeBuilder,
    this.handleBuilder,
    this.onRowsChanged,
    this.onMessage,
    this.onLeftOut,
    this.onFetch,
    this.onRefused,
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

  /// How wide a [RawDataGridColumn.selection] is: as your check box needs it, with
  /// the space round it.
  final double selectionExtent;

  /// Builds a heading.
  final Widget Function(BuildContext context, RawDataGridHeading<R> heading)
  headingBuilder;

  /// Builds a cell.
  final Widget Function(BuildContext context, RawDataGridCell<R> cell)
  cellBuilder;

  /// Draws a cell in the line of a group, and in the last line, which has the
  /// totals and stays at the bottom. What that one draws above itself, such as a
  /// shadow 1 pixel high, lies over the line of the last row. Null shows only the
  /// texts.
  final Widget Function(BuildContext context, RawDataGridSummary<R> summary)?
  summaryBuilder;

  /// Draws a cell of a row that isn't loaded, in a [RawDataGridController.lazy]:
  /// the cell's background, and a grey bar once it is
  /// [RawDataGridPlaceholder.isLate]. Null leaves it empty.
  final Widget Function(
    BuildContext context,
    RawDataGridPlaceholder<R> placeholder,
  )?
  placeholderBuilder;

  /// Draws that rows couldn't be loaded, in their place, with a button that calls
  /// `retry`. It is as wide as the grid and stays in sight while one of them is.
  /// The error is what [RawDataGridController.lazy]'s `load` threw: the grid shows
  /// nothing of it, and neither should you, unless it is meant for people to read.
  ///
  /// Null leaves the rows empty, and reports the error with
  /// [FlutterError.reportError].
  final Widget Function(BuildContext context, Object error, VoidCallback retry)?
  failureBuilder;

  /// Draws what stands under the headings while there are no rows, in all the room
  /// there. The text says why: "No rows", or "No results" after a search. Null
  /// draws nothing.
  final Widget Function(BuildContext context, String text)? emptyBuilder;

  /// Draws a frame round the selected cells, over them, also when it is only
  /// one. [WidgetState.focused] is in the states while the grid has the keyboard.
  /// Null draws nothing: then the cells show it with their own states.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  rangeBuilder;

  /// Draws what a finger drags to select more cells, such as a dot. After a tap
  /// it stands at the first corner of the selected cells and at the last. Null:
  /// a finger selects one cell at a time.
  final WidgetBuilder? handleBuilder;

  /// Called with the rows that people have changed in columns with a `withValue`:
  /// one after they typed, hundreds after they pasted. Put each `after` in the
  /// place of its `before` and give the controller the new rows
  /// ([RawDataGridController.rows]), which needs a `rowKey` for it.
  ///
  /// To undo a call, put each `before` there again. An [Actions] around the grid
  /// gets an [UndoTextIntent] for Ctrl+Z. Null: the grid is only to read.
  ///
  /// A [RawDataGridController.lazy] with a `save` puts and saves the rows itself. Then
  /// you need this only to undo ([RawDataGridController.change]).
  final ValueChanged<List<RawDataGridChange<R>>>? onRowsChanged;

  /// Called with what people should know: that values were left out as they pasted,
  /// that rows are loaded to be copied and how that went, and what wasn't saved. Show
  /// it in a toast that a screen reader reads: by then people may be elsewhere. Null:
  /// the grid tells only a screen reader.
  ///
  /// To say one of them in your own words there are [onLeftOut], [onFetch] and
  /// [onRefused].
  final ValueChanged<RawDataGridMessage>? onMessage;

  /// Called with how many values didn't fit in what people pasted: words in a
  /// column with numbers, or more rows than there are. Null: [onMessage] says it.
  final ValueChanged<int>? onLeftOut;

  /// Called when people copy, empty or paste over cells whose rows aren't loaded
  /// yet ([RawDataGridController.lazy]), if it takes longer than a tenth of a second
  /// or doesn't work. The grid loads all of them first, up to 10,000: what is copied
  /// is never less than what was selected.
  ///
  /// Tell people: who goes to a spreadsheet too early pastes what they had copied
  /// before. Null: [onMessage] says it.
  final ValueChanged<RawDataGridFetch>? onFetch;

  /// Called with the changes that weren't saved, after they have been taken back
  /// ([RawDataGridController.lazy]). Null: [onMessage] says it. The cells are marked
  /// either way.
  final ValueChanged<List<RawDataGridRefusal<R>>>? onRefused;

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
        DoubleProperty('selectionExtent', selectionExtent, defaultValue: 48),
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
          Widget Function(BuildContext context, RawDataGridSummary<R> summary)?
        >.has('summaryBuilder', summaryBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawDataGridPlaceholder<R> placeholder,
          )?
        >.has('placeholderBuilder', placeholderBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            Object error,
            VoidCallback retry,
          )?
        >.has('failureBuilder', failureBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, String text)?
        >.has('emptyBuilder', emptyBuilder),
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
      ..add(
        ObjectFlagProperty<ValueChanged<RawDataGridMessage>?>.has(
          'onMessage',
          onMessage,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onLeftOut', onLeftOut))
      ..add(
        ObjectFlagProperty<ValueChanged<RawDataGridFetch>?>.has(
          'onFetch',
          onFetch,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<List<RawDataGridRefusal<R>>>?>.has(
          'onRefused',
          onRefused,
        ),
      )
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
    for (final column in widget.controller.columns)
      column._placed(_grown, widget.selectionExtent),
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

  // A number, an amount or a date that is cut says something else.
  @override
  List<double> get gives => [
    for (final column in widget.controller.columns)
      column.resizable &&
              !column.numeric &&
              (column._write == null || column._isYesNo)
          ? 12
          : 0,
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
    _down
      ..addListener(_hover)
      ..addListener(_seeRows);
    _along.addListener(_slid);
    model.orders.addListener(_ordered);
    _watched.addListener(_look);
  }

  // The cells that are there, and what their states come from. They have one
  // listener together: with one each, every cell that is scrolled away would
  // have to be found among all the others.
  final _cells = <_CellState<R>>{};
  late final _watched = Listenable.merge([
    _hovered,
    movingId,
    _under,
    _narrow,
    model.orders,
    _keyboard,
    _chosen,
  ]);

  void _look() {
    for (final cell in _cells) {
      cell._look();
    }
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
    for (final timer in _fetches) {
      timer.cancel();
    }
    _hold?.cancel();
    _stopDrawing();
    model.orders.removeListener(_ordered);
    _watched.removeListener(_look);
    _down.dispose();
    _along.dispose();
    for (final node in _headings.values) {
      node.dispose();
    }
    super.dispose();
    _delegate.dispose();
    _hovered.dispose();
    _under.dispose();
    _narrow.dispose();
    _chosen.dispose();
    _keyboard.dispose();
    _byFinger.dispose();
    _edit.dispose();
    _text.dispose();
    _ownFocus?.dispose();
  }

  List<String> _groupedBy = const [];

  void _changed() {
    setState(_chose);
    _sayLoaded();
    if (identical(widget.controller.groupBy, _groupedBy)) return;
    // All lines stand elsewhere: at the top people see what is there now.
    _groupedBy = widget.controller.groupBy;
    _toTop();
  }

  void _toTop() {
    if (_down.hasClients) _down.jumpTo(0);
  }

  // Which rows are seen, for those to be loaded that aren't there.
  void _seeRows() {
    final loads = widget.controller._loads;
    if (loads == null) return;
    final (:first, :last) = _seen;
    loads.see(first ~/ widget.rowExtent, last ~/ widget.rowExtent);
  }

  // From where to where the rows are in sight.
  ({double first, double last}) get _seen {
    if (!_down.hasClients || !_down.position.hasViewportDimension) {
      return (first: 0, last: 0);
    }
    final ScrollPosition(:pixels, :viewportDimension) = _down.position;
    final first = math.max(0.0, pixels);
    return (
      first: first,
      last: math.max(
        first,
        pixels + viewportDimension - widget.headingExtent - .01,
      ),
    );
  }

  bool _sees(int row) {
    final (:first, :last) = _seen;
    return (row + 1) * widget.rowExtent > first &&
        row * widget.rowExtent < last;
  }

  // While the grid begins, those who listen to the controller are being built.
  bool _begins = false;

  // What couldn't be loaded last, and whether people wait at a cell.
  Object? _error;
  bool _waits = false;

  void _sayLoaded() {
    final controller = widget.controller, loads = controller._loads;
    if (loads == null) return;
    final error = loads.error;
    if (error != null && error != _error) {
      if (widget.failureBuilder == null && error is! Error) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            library: 'ui_core',
            context: ErrorDescription(
              'while the rows of a data grid were loaded',
            ),
          ),
        );
      }
      // What is loaded for a copy says it in its own way.
      if (_fetches.isEmpty) {
        rawAnnounce(
          context,
          RawWidgetsLocalizations.of(context).searchFailedMessage,
        );
      }
    }
    _error = error;
    if (controller.range.value case final range?
        when _waits && controller.rowAt(range.row) != null) {
      _waits = false;
      if (_keyboard.value) _sayAgain();
    }
  }

  // Whether columns have scrolled away under the pinned ones at either side.
  final _under = ValueNotifier((start: false, end: false));
  // Whether a total has gone under the name of a group, which reaches over the
  // columns before it.
  final _narrow = ValueNotifier(false);

  void _slid() {
    if (!_along.hasClients) return;
    final ScrollPosition(:pixels, :maxScrollExtent) = _along.position;
    _narrow.value = _grid?.isNarrow ?? false;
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
    _groupedBy = to.groupBy;
    _error = to._loads?.error;
    to
      .._grid = this
      ..addListener(_changed)
      ..range.addListener(_chose);
    _begins = true;
    _seeRows();
    _begins = false;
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
      controller.selectCell(_grid?.firstSeen ?? 0, controller._named);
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
    } else if (_toggleKey(event) || _selectKey(event)) {
      return KeyEventResult.handled;
    } else if (_isEditable) {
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

  // Opens a group or closes it, and a row of a tree from its first cell.
  bool _toggleKey(KeyEvent event) {
    final controller = widget.controller, range = controller.range.value!;
    final line = controller._lines[range.row], keys = HardwareKeyboard.instance;
    final isKey = switch (event.logicalKey) {
      LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter => true,
      LogicalKeyboardKey.space => line.row == null,
      _ => false,
    };
    if (!isKey ||
        !line.holds ||
        line.row != null && range.column != controller._named ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return false;
    }
    if (event is KeyDownEvent) _toggle(line);
    return true;
  }

  // Selects the rows of the selected cells in a column of check boxes, or none of
  // them if the one with the keyboard is.
  bool _selectKey(KeyEvent event) {
    final controller = widget.controller,
        range = controller.range.value!,
        keys = HardwareKeyboard.instance,
        row = controller.rowAt(range.row);
    final isKey = switch (event.logicalKey) {
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter ||
      LogicalKeyboardKey.space => true,
      _ => false,
    };
    if (!isKey ||
        row == null ||
        !controller._columnOf(range.column).selectsRows ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return false;
    }
    if (event is KeyDownEvent) {
      _selectRows(range, selected: !controller.isSelected(row));
    }
    return true;
  }

  void _selectRows(RawDataGridRange range, {required bool selected}) {
    final controller = widget.controller;
    unawaited(
      _withRows(range.firstRow, range.lastRow, (first, last) {
        final rows = [for (var i = first; i <= last; i++) ?controller.rowAt(i)];
        // Shift starts at the row with the keyboard, also when people went up.
        controller.setSelected(
          range.row == range.lastRow ? rows.reversed : rows,
          selected: selected,
        );
        _sayAgain();
        return RawDataGridFetchResult.done;
      }, again: () => _selectRows(range, selected: selected)),
    );
  }

  void _toggle(_Line<R> line) {
    // Two presses on an arrow aren't a double click on the cell.
    _pressed = null;
    widget.controller._toggle(line);
    _sayAgain();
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
        if (isDown) unawaited(_copy(cuts: true));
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

  bool get _isEditable =>
      widget.onRowsChanged != null || widget.controller.savesChanges;

  bool _canChange(RawDataGridColumn<R> column) =>
      _isEditable && column.isEditable;

  // Why what was typed last in a cell isn't saved.
  String? _errorOf(Object key, String column) =>
      switch (widget.controller._saves?.refusalOf(key, column)) {
        null => null,
        (change: _, :final reason, error: _) =>
          reason ?? RawWidgetsLocalizations.of(context).saveFailedMessage,
      };

  void _wereRefused(
    List<(Object key, String? column, GridRefusal<R> refusal)> refused,
  ) {
    final words = RawWidgetsLocalizations.of(context),
        controller = widget.controller;
    final refusals = [
      for (final (key, column, refusal && (:change, :reason, :error))
          in refused)
        RawDataGridRefusal(
          settled: controller._saves!.untilOver(key, refusal),
          change: RawDataGridChange(before: change.before, after: change.after),
          errorText: reason ?? words.saveFailedMessage,
          error: error,
          edit:
              controller._ids.contains(column) &&
                  controller._lines.placeOf(key) != null
              ? () => _editAt(key, column!)
              : null,
        ),
    ];
    if (widget.onRefused case final tell?) return tell(refusals);
    if (widget.onMessage != null) return _tellRefused(refusals);
    rawAnnounce(
      context,
      {for (final refusal in refusals) refusal.errorText}
          .join(words.listSeparator),
    );
  }

  void _tell(
    String text,
    RawDataGridMessageKind kind, {
    (String, VoidCallback)? action,
    Future<void>? done,
  }) => widget.onMessage?.call(
    RawDataGridMessage(
      text: text,
      kind: kind,
      actionLabel: action?.$1,
      onAction: action?.$2,
      done: done,
    ),
  );

  void _tellRefused(List<RawDataGridRefusal<R>> refusals) {
    final words = RawWidgetsLocalizations.of(context), first = refusals.first;
    final isLost = first.error != null;
    _tell(
      [
        words.saveFailedMessage,
        if (refusals.length > 1)
          words.rowCountLabel(refusals.length)
        else if (!isLost)
          first.errorText,
      ].join(': '),
      RawDataGridMessageKind.error,
      action: isLost
          ? (words.retryButtonLabel, widget.controller.retry)
          : switch (first.edit) {
              final edit? => (words.editButtonLabel, edit),
              null => null,
            },
      done: Future.wait([for (final refusal in refusals) refusal.settled]),
    );
  }

  // That rows are loaded for what people do, and then how it went.
  Future<void> _tellFetch(RawDataGridFetch fetch) async {
    final words = RawWidgetsLocalizations.of(context), over = Completer<void>();
    final rows = switch (fetch.rowCount) {
      final count? => words.rowCountLabel(count),
      null => null,
    };
    if (fetch.isLoading) {
      _tell(
        [words.loadingLabel, ?rows].join(': '),
        RawDataGridMessageKind.loading,
        done: over.future,
      );
    }
    final went = await fetch.result;
    if (mounted) {
      switch (went) {
        case RawDataGridFetchResult.done when fetch.copies:
          _tell(words.copiedLabel, RawDataGridMessageKind.success);
        case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
          break;
        case RawDataGridFetchResult.late:
          // The press on the button is what the browser asks for.
          _tell(
            rows ?? words.loadingLabel,
            RawDataGridMessageKind.info,
            action: (words.copyButtonLabel, fetch.again),
          );
        case RawDataGridFetchResult.failed:
          _tell(
            words.searchFailedMessage,
            RawDataGridMessageKind.error,
            action: (words.retryButtonLabel, fetch.again),
          );
        case RawDataGridFetchResult.tooMany:
          _tell(
            words.rowLimitLabel(RawDataGridFetch.rowLimit),
            RawDataGridMessageKind.warning,
          );
      }
    }
    over.complete();
  }

  void _editAt(Object key, String column) {
    final controller = widget.controller,
        place = controller._lines.placeOf(key);
    if (!mounted || place == null || !controller._ids.contains(column)) return;
    controller.selectCell(place, column);
    _focus.requestFocus();
    // What was refused is a yes or a no, and there is nothing to type.
    controller.columns[_placeOf(column)]._isYesNo ? _reveal() : _open();
    _sayAgain();
  }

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
    final column = controller.columns[_placeOf(range.column)],
        row = controller.rowAt(range.row);
    if (row == null || !_canChange(column) || typed && column._isYesNo) {
      return false;
    }
    if (column._isYesNo) {
      _turn();
      return true;
    }
    _reveal();
    final key = controller._keys.first,
        before = typed ? null : column._plainOf(row, context);
    if (before != null) {
      // What was refused is there again, to be mended.
      final refused = controller._saves?.refusalOf(key, range.column);
      _write(
        refused == null
            ? before
            : column._plainOf(refused.change.after, context),
        isSelected: selectsAll,
      );
    }
    _wasEmpty = false;
    _edit.value = _Edit(
      row: key,
      column: range.column,
      before: before,
      errorText: typed ? null : _errorOf(key, range.column),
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
    final row = controller.rowAt(range.row)!,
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
    controller._saves?.forget(edit.row, edit.column);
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
    if (_edit.value case final edit?) {
      // People have seen why, and leave it as it was.
      widget.controller._saves?.forget(edit.row, edit.column);
    }
    _close();
    _sayAgain();
  }

  void _enter({bool up = false}) {
    if (!_submit()) return;
    final controller = widget.controller, range = controller.range.value!;
    final by = up ? -1 : 1, count = controller.rowCount;
    var to = range.row + by;
    // Not into the line of a group, where nothing can be typed.
    while (to >= 0 && to < count && controller._lines[to].sumsUp) {
      to += by;
    }
    if (to >= 0 && to < count) {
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
      final line = controller._lines[at ~/ ids.length];
      if (_canChange(column) && !line.sumsUp) {
        controller.selectCell(at ~/ ids.length, id);
        _reveal();
        column._isYesNo || line.waits
            ? _passing = true
            : _open(selectsAll: true);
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
    final row = controller.rowAt(range.row);
    if (row == null) return;
    final now = controller.columns[_placeOf(range.column)].valueOf!(row);
    _changeAll(
      (row, column, _, _) =>
          column._isYesNo ? column._change(row, now != true, context) : null,
    );
    _sayAgain();
  }

  void _clear([RawDataGridRange? range]) {
    if (_edit.value != null) return;
    _changeAll(
      (row, column, _, _) => column._put(row, '', context),
      range: range,
    );
    _sayAgain();
  }

  // How many are still waiting for rows, and what would tell people so.
  final _fetches = <Timer>{};

  // Calls [act] once all rows from [first] to [last] are there, with their places
  // by then, and at once if they are there now. [again] does the same once more.
  // Who selects up to the end means all there are, also where nobody knows how
  // many: then it [goesOn]. A screen reader [says] that it is done.
  Future<void> _withRows(
    int first,
    int last,
    FutureOr<RawDataGridFetchResult> Function(int first, int last) act, {
    required VoidCallback again,
    bool goesOn = true,
    bool copies = false,
    String? says,
  }) async {
    final loads = widget.controller._loads;
    final isOpen =
        loads != null && goesOn && !loads.isCounted && last >= loads.length - 1;
    if (loads != null && loads.isCounted) {
      last = math.min(last, loads.length - 1);
    }
    final end = isOpen ? first + RawDataGridFetch.rowLimit : last;
    if (loads == null || loads.missing(first, end) == 0) {
      final went = await act(
        first,
        loads == null ? last : math.min(last, loads.length - 1),
      );
      if (mounted && says != null && went == RawDataGridFetchResult.done) {
        rawAnnounce(context, says);
      }
      return;
    }
    final result = Completer<RawDataGridFetchResult>();
    final words = RawWidgetsLocalizations.of(context);
    var isTold = false;
    // The app shows it, and that is heard too. Without one the grid [says] it.
    void tell(String? says, {bool isLoading = false}) {
      if (widget.onFetch ?? (widget.onMessage == null ? null : _tellFetch)
          case final onFetch?) {
        if (isTold) return;
        isTold = true;
        onFetch(
          RawDataGridFetch(
            rowCount: isOpen ? null : last - first + 1,
            copies: copies,
            isLoading: isLoading,
            result: result.future,
            again: again,
          ),
        );
      } else if (says != null) {
        rawAnnounce(context, says);
      }
    }

    final waits = Timer(
      const Duration(milliseconds: 100),
      () => tell(words.loadingLabel, isLoading: true),
    );
    _fetches.add(waits);
    final went = await _fetch(loads, first, end, isOpen, act);
    waits.cancel();
    _fetches.remove(waits);
    if (mounted) {
      switch (went) {
        case RawDataGridFetchResult.done:
          if (!isTold && says != null) rawAnnounce(context, says);
        case RawDataGridFetchResult.cancelled:
          break;
        case RawDataGridFetchResult.late:
          tell(null);
        case RawDataGridFetchResult.failed:
          tell(words.searchFailedMessage);
        case RawDataGridFetchResult.tooMany:
          tell(words.rowLimitLabel(RawDataGridFetch.rowLimit));
      }
    }
    result.complete(went);
  }

  Future<RawDataGridFetchResult> _fetch(
    GridLoads<R> loads,
    int first,
    int last,
    bool isOpen,
    FutureOr<RawDataGridFetchResult> Function(int first, int last) act,
  ) async {
    if (!isOpen && loads.missing(first, last) > RawDataGridFetch.rowLimit) {
      return RawDataGridFetchResult.tooMany;
    }
    // Rows that are loaded anew meanwhile may stand elsewhere.
    final (:areThere, first: from, last: to) = await loads.fetch(first, last);
    if (!mounted || areThere == null || loads != widget.controller._loads) {
      return RawDataGridFetchResult.cancelled;
    }
    if (!areThere) return RawDataGridFetchResult.failed;
    if (isOpen && !loads.isCounted) return RawDataGridFetchResult.tooMany;
    return act(from, math.min(to, loads.length - 1));
  }

  Future<void> _pasteCopied() async {
    final copied = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || _edit.value != null) return;
    if (copied?.text case final text? when text.isNotEmpty) _paste(text);
  }

  void _paste(String text, [RawDataGridRange? into]) {
    final controller = widget.controller,
        range = into ?? controller.range.value;
    if (range == null || !_isEditable) return;
    if (controller._withText(controller._ids).isEmpty) return;
    final cells = readCells(text);
    if (_copied case (text: final copied, :final summaries)
        when copied == text) {
      // Groups and totals were copied with the rows, and have no place here.
      for (final y in summaries.reversed) {
        cells.removeAt(y);
      }
    }
    if (cells case [[final only]]) {
      _changeAll(
        (row, column, _, _) => column._put(row, only, context),
        range: range,
      );
      return _sayAgain();
    }
    unawaited(
      _withRows(
        range.firstRow,
        range.firstRow + cells.length - 1,
        (first, _) {
          _pasteCells(cells, range, first);
          return RawDataGridFetchResult.done;
        },
        goesOn: false,
        again: () => _paste(text, range),
      ),
    );
  }

  // From the row [top] on, and from the first column of [range].
  void _pasteCells(List<List<String>> cells, RawDataGridRange range, int top) {
    final controller = widget.controller,
        ids = controller._withText(controller._ids),
        start = math.max(
          0,
          ids.indexOf(
            controller._withText(range.columns).firstOrNull ?? ids.first,
          ),
        ),
        wide = cells.fold(0, (most, line) => math.max(most, line.length)),
        columns = math.min(wide, ids.length - start);
    // They go from row to row, past the lines of groups.
    final lines = <int>[];
    for (
      var i = top;
      i < controller.rowCount && lines.length < cells.length;
      i++
    ) {
      if (controller.rowAt(i) != null) lines.add(i);
    }
    if (lines.isEmpty) return;
    final rows = lines.length, first = (row: lines.first, column: ids[start]);
    // Who has gone on while rows were loaded isn't called back.
    if (controller.range.value == range) {
      controller._select(
        at: first,
        from: first,
        to: (row: lines.last, column: ids[start + columns - 1]),
      );
    }
    _change(
      (row, column, y, x) =>
          x < cells[y].length ? column._put(row, cells[y][x], context) : null,
      first: lines.first,
      last: lines.last,
      columns: ids.sublist(start, start + columns),
      beyond: [
        for (final (y, line) in cells.indexed)
          for (final (x, cell) in line.indexed)
            if (cell.isNotEmpty && (y >= rows || x >= columns)) cell,
      ].length,
    );
    _sayAgain();
  }

  // Changes all cells in [range], or all that are selected.
  void _changeAll(
    R? Function(R row, RawDataGridColumn<R> column, int y, int x) change, {
    RawDataGridRange? range,
  }) {
    final cells = range ?? widget.controller.range.value;
    if (cells == null ||
        !cells.columns.any(
          (id) => _canChange(widget.controller.columns[_placeOf(id)]),
        )) {
      return;
    }
    unawaited(
      _withRows(cells.firstRow, cells.lastRow, (first, last) {
        _change(change, first: first, last: last, columns: cells.columns);
        return RawDataGridFetchResult.done;
      }, again: () => _changeAll(change, range: cells)),
    );
  }

  // Changes cells at once: [change] gets each row, as the cells before have left
  // it, and the place among the rows and columns, and gives null for a cell that it
  // leaves alone. It tells how many values couldn't be
  // put, with those that were [beyond] the last row or column.
  void _change(
    R? Function(R row, RawDataGridColumn<R> column, int y, int x) change, {
    required int first,
    required int last,
    required List<String> columns,
    int beyond = 0,
  }) {
    final controller = widget.controller;
    final changed = [
      for (final id in columns) controller.columns[_placeOf(id)],
    ];
    final changes = <RawDataGridChange<R>>[];
    var left = beyond, y = -1;
    for (var i = first; i <= last; i++) {
      final before = controller.rowAt(i);
      if (before == null) continue;
      y++;
      var after = before;
      for (final (x, column) in changed.indexed) {
        if (!_canChange(column)) continue;
        try {
          final changed = change(after, column, y, x);
          if (changed == null) continue;
          after = changed;
          controller._saves?.forget(controller._keyOf(before), column.id);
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
    final says = RawWidgetsLocalizations.of(context).valuesLeftOutLabel(left);
    widget.onMessage == null
        ? rawAnnounce(context, says)
        : _tell(says, RawDataGridMessageKind.warning);
  }

  void _send(List<RawDataGridChange<R>> changes) {
    if (changes.isEmpty) return;
    final controller = widget.controller;
    controller.savesChanges
        ? controller.change(changes)
        : controller._hold([for (final change in changes) change.before]);
    widget.onRowsChanged?.call(changes);
  }

  // The rows that were changed go to their places, once no mouse is drawing. The
  // one with the keyboard stays where it is on the screen.
  void _settle() {
    if (_drawing) return;
    final controller = widget.controller, before = controller.range.value?.row;
    controller._settle();
    final after = controller.range.value?.row;
    if (before != null && after != null) _shift(after - before);
  }

  // The rows have moved by so many lines, and people go with them.
  void _shift(int lines) {
    if (lines == 0 || !_down.hasClients) return;
    final ScrollPosition(:pixels, :viewportDimension, :maxScrollExtent) =
        _down.position;
    // As far as the rows go that there are now, which are laid out after this.
    final end =
        widget.headingExtent +
        widget.controller.rowCount * widget.rowExtent -
        viewportDimension;
    final to = clampDouble(
      pixels + lines * widget.rowExtent,
      0,
      math.max(0, end),
    );
    _down.jumpTo(math.min(to, maxScrollExtent));
    if (to > maxScrollExtent) _down.position.correctPixels(to);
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
      if (!column.selectsRows) _startDrawing(EdgePull.marks);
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
      // On a check box Shift is for the rows.
      extend:
          HardwareKeyboard.instance.isShiftPressed &&
          !controller.columns[cell.column].selectsRows,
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
    final grid = _grid;
    if (grid == null || !_drawing) return;
    final cell = grid.cellNearest(
      grid.globalToLocal(_pointer),
      // Who goes over the foot on the way out hasn't come to the last row.
      foot: grid.isFoot(widget.controller._from.row),
    );
    if (cell == null) return;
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

  // What was copied last, and which of its lines are no rows.
  ({String text, List<int> summaries})? _copied;

  // In quotes where a spreadsheet would read several cells.
  static String _quoted(String text) => text.contains(RegExp('["\t\r\n]'))
      ? '"${text.replaceAll('"', '""')}"'
      : text;

  // What a group is called, or the line with the totals.
  String _labelOf(_Line<R> line) {
    final words = RawWidgetsLocalizations.of(context);
    final by = line.by;
    if (by == null) return words.totalLabel;
    final text = switch (line.group) {
      null => by.textOf(line.rows.first, context),
      RawDataGridGroup(:final label?) => label,
      RawDataGridGroup(value: null) => '',
      RawDataGridGroup(:final value?) =>
        by._write?.call(value, context) ?? '$value',
    };
    return text.isEmpty ? words.emptyValueLabel : text;
  }

  // The copy that counts: one that still waits for rows would write over what
  // people have copied since.
  Object? _copying;

  Future<void> _copy({RawDataGridRange? range, bool cuts = false}) async {
    final cells = range ?? widget.controller.range.value;
    if (cells == null) return;
    final columns = widget.controller._withText(cells.columns);
    if (columns.isEmpty) return;
    final mine = _copying = Object();
    final loads = widget.controller._loads;
    final waits =
        loads != null && loads.missing(cells.firstRow, cells.lastRow) > 0;
    await _withRows(
      cells.firstRow,
      cells.lastRow,
      (first, last) async {
        if (_copying != mine) return RawDataGridFetchResult.cancelled;
        final text = _textOf(columns, first, last);
        try {
          await Clipboard.setData(ClipboardData(text: text));
        } on PlatformException {
          if (!waits) rethrow;
          return RawDataGridFetchResult.late;
        }
        if (cuts && mounted) {
          _change(
            (row, column, _, _) => column._put(row, '', context),
            first: first,
            last: last,
            columns: columns,
          );
          _sayAgain();
        }
        return RawDataGridFetchResult.done;
      },
      copies: true,
      says: RawWidgetsLocalizations.of(context).copiedLabel,
      again: () => unawaited(_copy(range: cells, cuts: cuts)),
    );
  }

  // The cells of [ids] for a spreadsheet, in the rows from [first] to [last].
  String _textOf(List<String> ids, int first, int last) {
    final controller = widget.controller;
    final named = controller._named;
    final columns = [for (final id in ids) controller.columns[_placeOf(id)]];
    final summaries = <int>[], lines = <String>[];
    for (var i = first; i <= last; i++) {
      final line = controller._lines[i], row = line.row;
      if (row == null) summaries.add(lines.length);
      lines.add(
        [
          for (final column in columns)
            _quoted(
              row != null
                  ? column._copyOf(row, context)
                  : [
                      if (column.id == named) _labelOf(line),
                      column._totalText(
                        line.totalOf(column),
                        context,
                        copies: true,
                      ),
                    ].where((text) => text.isNotEmpty).join(' '),
            ),
        ].join('\t'),
      );
    }
    final text = lines.join('\n');
    _copied = (text: text, summaries: summaries);
    return text;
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
    final line = controller._lines[at.row], row = line.row;
    _waits = line.waits;
    final isCounted = controller._loads?.isCounted ?? true;
    String say(String id) {
      final column = controller.columns[_placeOf(id)];
      if (row != null && column.selectsRows) {
        return controller.isSelected(row)
            ? words.selectedLabel
            : words.selectRowLabel;
      }
      final text = row == null
          ? column._totalText(line.totalOf(column), context)
          : column.textOf(row, context);
      return text.isEmpty ? words.emptyValueLabel : text;
    }

    final first = controller._named, otherRow = at.row != before?.row;
    final column = controller.columns[_placeOf(at.column)];
    rawAnnounce(
      context,
      [
        if (line.waits) words.loadingLabel,
        if (otherRow && line.sumsUp) _labelOf(line),
        if (otherRow && line.by != null) words.rowCountLabel(line.rowCount),
        if (otherRow && row != null && at.column != first) say(first),
        if (row != null || line.sumsUp && column.hasTotal) ...[
          if (at.column != before?.column && !column.selectsRows) column.label,
          say(at.column),
          ?_errorOf(line.key, at.column),
        ],
        if (otherRow && line.holds)
          controller._isOpen(line) ? words.expandedLabel : words.collapsedLabel,
        if (otherRow && isCounted)
          line.count > 0
              ? words.treeLevelHint(
                  line.depth + 1,
                  line.position + 1,
                  line.count,
                )
              : words.positionLabel(at.row + 1, controller.rowCount),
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
                  row: controller.rowAt(index)!,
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

  // Which of these rows couldn't be loaded, up to the next one that could.
  ({int first, int last})? _failedIn(int first, int last) {
    final loads = widget.controller._loads;
    if (loads?.error == null) return null;
    int? from;
    for (var i = first; i <= last; i++) {
      if (loads!.errorAt(i) != null) {
        from ??= i;
      } else if (from != null) {
        return (first: from, last: i - 1);
      }
    }
    return from == null ? null : (first: from, last: last);
  }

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
    GridExtra.failure => switch ((
      widget.failureBuilder,
      widget.controller._loads?.error,
    )) {
      (final build?, final error?) => ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.topStart,
          minHeight: 0,
          maxHeight: double.infinity,
          child: build(context, error, widget.controller.retry),
        ),
      ),
      _ => null,
    },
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
                    _seeRows();
                    return false;
                  },
                  child: _withEmpty(
                    _gestures(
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
                        failed: _failedIn,
                        isComing:
                            controller._loads?.isComing ?? (_, _) => false,
                        summaries: (
                          has: (row) => controller._lines[row].sumsUp,
                          hasFoot: controller._lines.hasFoot,
                          columns: {
                            for (final (i, column)
                                in controller.columns.indexed)
                              if (column.hasTotal) i,
                          },
                        ),
                        delegate: _delegate..refresh(),
                      ),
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

  // Under the headings while there are no rows, and under the scroll bars.
  Widget _withEmpty(Widget child) {
    final controller = widget.controller, build = widget.emptyBuilder;
    final isEmpty = build != null && controller.rowCount == 0;
    final words = RawWidgetsLocalizations.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (isEmpty)
          Positioned.fill(
            top: widget.headingExtent,
            child: build(
              context,
              controller.rows.isEmpty && controller.query.isEmpty
                  ? words.noRowsLabel
                  : words.noResultsLabel,
            ),
          ),
      ],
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
                  line: controller._lines[y - 1],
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
    final selection = !column.selectsRows || controller._loads != null
        ? null
        : controller.selectedCount == 0
        ? RawDataTableSelection.none
        : controller.pageSelection;
    final selectAll = selection == null || controller.filteredRows.isEmpty
        ? null
        : controller.togglePage;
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
              selection: selection,
              onSelectAll: selectAll,
            ),
          ),
        );
    Widget checkBox() {
      final button = RawButton(
        focusNode: selectAll == null ? null : node,
        onPressed: selectAll,
        role: RawButtonRole.checkbox,
        checked: selection == RawDataTableSelection.all,
        mixed: selection == RawDataTableSelection.some,
        semanticLabel: RawWidgetsLocalizations.of(context).selectAllButtonLabel,
        excludeSemantics: true,
        builder: (context, states, _) => heading(context, states),
      );
      // A disabled button can't take the keyboard, but the heading still can.
      return selectAll != null
          ? button
          : MergeSemantics(
              child: Focus(focusNode: node, child: button),
            );
    }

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
            child: selection != null
                ? checkBox()
                : column.sortable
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
              builder: switch (widget.edgeBuilder) {
                // Its edge is at the other side.
                final build? when column.pinned == RawDataGridPin.end => (
                  context,
                  states,
                ) => Transform.flip(flipX: true, child: build(context, states)),
                final build => build,
              },
            ),
          ),
      ],
    );
  }
}

class _Cell<R extends Object> extends StatefulWidget {
  const _Cell({
    required this.grid,
    required this.line,
    required this.index,
    required this.column,
  });

  final _RawDataGridState<R> grid;
  final _Line<R> line;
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

  // Whether it is the cell at [column]: in a group the first one covers several.
  bool _isAt(int column) {
    if (column == widget.column) return true;
    if (!widget.line.sumsUp) return false;
    final covered = widget.grid._grid?.covered ?? const [];
    return covered.contains(widget.column) && covered.contains(column);
  }

  Set<WidgetState> get _now {
    final grid = widget.grid, range = grid._chosen.value;
    final row = widget.line.row;
    return {
      if (grid._hovered.value == widget.index) WidgetState.hovered,
      if (grid.movingId.value == _column.id) WidgetState.dragged,
      // The name of a group lies over no column while it is wider than its own.
      if (grid._isOver(widget.column) &&
          (!widget.line.sumsUp ||
              grid._narrow.value ||
              grid._grid?.covered.firstOrNull != widget.column))
        WidgetState.scrolledUnder,
      if (grid._keyboard.value && _isCurrent) WidgetState.focused,
      if (grid._errorOf(widget.line.key, _column.id) != null) WidgetState.error,
      if (row != null && grid.widget.controller.isSelected(row) ||
          range != null &&
              (range.first != range.last || range.columns.length > 1) &&
              widget.index >= range.first &&
              widget.index <= range.last &&
              range.columns.any(_isAt))
        WidgetState.selected,
    };
  }

  bool get _isCurrent {
    final range = widget.grid._chosen.value;
    return range != null && range.row == widget.index && _isAt(range.column);
  }

  void _look() {
    final now = _now, current = _isCurrent;
    if (setEquals(now, _states) &&
        current == _current &&
        !now.contains(WidgetState.error)) {
      return;
    }
    setState(() {
      _states = now;
      _current = current;
    });
  }

  @override
  void initState() {
    super.initState();
    widget.grid._cells.add(this);
  }

  @override
  void didUpdateWidget(_Cell<R> old) {
    super.didUpdateWidget(old);
    _states = _now;
    _current = _isCurrent;
  }

  @override
  void dispose() {
    widget.grid._cells.remove(this);
    super.dispose();
  }

  // A mouse has chosen the cell already, a finger and a screen reader have not.
  void _put(Object? value) {
    final grid = widget.grid;
    if (!grid._ask((row: widget.index, column: widget.column))) return;
    final before = grid.widget.controller.rowAt(widget.index)!,
        after = _column._change(before, value, context);
    if (identical(after, before)) return;
    grid._send([RawDataGridChange(before: before, after: after)]);
  }

  // The same for what opens a group, or a row of a tree.
  void _toggle() {
    final grid = widget.grid;
    if (grid._ask((row: widget.index, column: widget.column))) {
      grid._toggle(widget.line);
    }
  }

  @override
  Widget build(BuildContext context) {
    final _Cell(:grid, :line, :index) = widget;
    final row = line.row;
    if (line.waits) return _waiting();
    final controller = grid.widget.controller,
        place = (row: index, column: widget.column),
        words = RawWidgetsLocalizations.of(context),
        canChange = row != null && grid._canChange(_column),
        isFirst =
            _column.id ==
            (row == null ? controller._ids.first : controller._named),
        isOpen = controller._isOpen(line),
        toggle = isFirst && line.holds ? _toggle : null,
        error = grid._errorOf(line.key, _column.id);
    if (row != null && _column.selectsRows) return _selects(row);
    final turns = canChange && _column._isYesNo;
    final cell = Semantics(
      hint: error,
      selected: _states.contains(WidgetState.selected) || _current
          ? true
          : null,
      expanded: toggle == null ? null : isOpen,
      onTap: row == null && toggle != null
          ? toggle
          : turns
          ? () => _put(_column.valueOf?.call(row) != true)
          : () => grid._press(place, opens: true),
      customSemanticsActions: {
        CustomSemanticsAction(
          label: isOpen
              ? words.expandedIconTapHint
              : words.collapsedIconTapHint,
        ): ?toggle,
        if (canChange && !turns)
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
      child: row == null
          ? _summary(
              isFirst ? grid._labelOf(line) : null,
              toggle,
              isOpen: isOpen,
            )
          : grid.widget.cellBuilder(
              context,
              RawDataGridCell(
                row: row,
                index: index,
                column: _column,
                text: _column.textOf(row, context),
                states: _states,
                isRowSelected: controller.isSelected(row),
                errorText: error,
                onChanged: canChange ? _put : null,
                depth: controller._childrenOf != null && isFirst
                    ? line.depth
                    : null,
                isOpen: line.holds && isOpen,
                onToggle: toggle,
              ),
            ),
    );
    // One thing for a screen reader, also with a tooltip or a checkbox in it.
    return error == null
        ? (turns ? MergeSemantics(child: cell) : cell)
        : MergeSemantics(
            child: CellReason(
              isAt:
                  _current && grid._keyboard.value && grid._edit.value == null,
              child: cell,
            ),
          );
  }

  // The same for the check box of a row, which has the whole cell for a press.
  void _select() {
    final grid = widget.grid, controller = grid.widget.controller;
    if (!grid._ask((row: widget.index, column: widget.column))) return;
    controller.toggle(
      controller.rowAt(widget.index)!,
      extend: HardwareKeyboard.instance.isShiftPressed,
    );
    grid._sayAgain();
  }

  Widget _selects(R row) {
    final _Cell(:grid, :index) = widget;
    final controller = grid.widget.controller,
        words = RawWidgetsLocalizations.of(context),
        name = controller._columnOf(controller._named).textOf(row, context),
        isSelected = controller.isSelected(row);
    return Semantics(
      label: name.isEmpty ? words.selectRowLabel : words.selectForLabel(name),
      checked: isSelected,
      selected: _current ? true : null,
      onTap: _select,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _select,
        child: grid.widget.cellBuilder(
          context,
          RawDataGridCell(
            row: row,
            index: index,
            column: _column,
            text: '',
            states: _states,
            isRowSelected: isSelected,
            onChanged: (_) => _select(),
          ),
        ),
      ),
    );
  }

  // A row that isn't there yet, or that couldn't be loaded.
  Widget _waiting() {
    final _Cell(:grid, :index, :column) = widget;
    final controller = grid.widget.controller, loads = controller._loads!;
    final isLoading = loads.errorAt(index) == null && !_column.selectsRows;
    return Semantics(
      label: isLoading && _column.id == controller._named
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      selected: _current ? true : null,
      onTap: () => grid._press((row: index, column: column)),
      child: ExcludeSemantics(
        child: grid.widget.placeholderBuilder?.call(
          context,
          RawDataGridPlaceholder(
            index: index,
            column: _column,
            states: _states,
            isLate: isLoading && loads.isSlow,
          ),
        ),
      ),
    );
  }

  Widget _summary(String? label, VoidCallback? toggle, {required bool isOpen}) {
    final _Cell(:grid, :line) = widget;
    final text = _column._totalText(line.totalOf(_column), context);
    final build = grid.widget.summaryBuilder;
    return build == null
        ? Text([?label, text].where((text) => text.isNotEmpty).join(' '))
        : build(
            context,
            RawDataGridSummary(
              rows: line.rows,
              rowCount: line.rowCount,
              column: _column,
              groupedBy: line.by,
              label: label,
              text: text,
              states: _states,
              depth: line.depth,
              isOpen: isOpen,
              onToggle: toggle,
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
            readOnly: !grid._isEditable || touch && edit == null,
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
