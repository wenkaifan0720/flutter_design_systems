import 'package:flutter/foundation.dart';

import 'data_grid.dart';
import 'data_table.dart';

/// Some of the rows that a server or a database has, which a [RawDataGrid] asks
/// for ([RawDataGridController.lazy]): [count] of them from [first] on, in the
/// order of [sortColumn], among those that [query] finds.
///
/// {@category Data display}
@immutable
class RawDataGridRequest<R extends Object> {
  /// Made by the grid. In a test you can make one yourself.
  const RawDataGridRequest({
    required this.first,
    required this.count,
    this.after,
    this.query = '',
    this.sortColumn,
    this.sortDirection = RawSortDirection.ascending,
  });

  /// The place of the first row, from 0.
  final int first;

  /// How many rows to answer with: as many as `rowsPerLoad` of the controller says, or
  /// up to 1,000 when people copy many. Fewer will do if the answer has a
  /// [RawDataGridResponse.rowCount]: the grid asks for the rest.
  final int count;

  /// The row before [first], for a server that goes on after the last row it gave
  /// and knows no places. Null at the top, and where people went on past rows
  /// that weren't loaded, which they can't when the answers have no
  /// [RawDataGridResponse.rowCount].
  final R? after;

  /// What people search for: [RawDataGridController.query].
  final String query;

  /// The id of the column to sort by; null for the order that the rows have.
  final String? sortColumn;

  /// Which way to sort.
  final RawSortDirection sortDirection;

  @override
  String toString() =>
      'RawDataGridRequest($count from $first'
      '${query.isEmpty ? '' : ', "$query"'}'
      '${sortColumn == null ? '' : ', $sortColumn ${sortDirection.name}'})';
}

/// The answer to a [RawDataGridRequest].
///
/// {@category Data display}
@immutable
class RawDataGridResponse<R extends Object> {
  /// An answer with [rows].
  const RawDataGridResponse({required this.rows, this.rowCount});

  /// The rows that were asked for, in their order.
  final List<R> rows;

  /// How many rows there are in all. Leave it out if the server doesn't know:
  /// then the grid asks for one part after the other, and fewer rows than it
  /// asked for are the last ones.
  final int? rowCount;

  @override
  String toString() =>
      'RawDataGridResponse(${rows.length} of ${rowCount ?? 'an unknown number'})';
}

/// Rows that a [RawDataGrid] loads because people copy cells in them, empty them
/// or paste over them, in the callback `onFetch` of the grid.
///
/// {@category Data display}
class RawDataGridFetch {
  /// Made by the grid.
  const RawDataGridFetch({
    required this.rowCount,
    required this.copies,
    required this.isLoading,
    required this.result,
    required this.again,
  });

  /// How many rows are loaded at most for people to copy or change them.
  static const int rowLimit = 10000;

  /// How many rows people have selected for it; null if nobody knows where the
  /// rows end yet.
  final int? rowCount;

  /// Whether it is for copying. Then say so once it is done: people wait for it
  /// before they go to their spreadsheet.
  final bool copies;

  /// Whether the rows are on their way. False if it has ended already, such as with
  /// [RawDataGridFetchResult.tooMany].
  final bool isLoading;

  /// How it went, once it has.
  final Future<RawDataGridFetchResult> result;

  /// Does what people wanted once more, such as for a button that says "Copy" or
  /// "Try again".
  final VoidCallback again;
}

/// How it went ([RawDataGridFetch.result]).
///
/// {@category Data display}
enum RawDataGridFetchResult {
  /// The cells are copied or changed.
  done,

  /// The rows are there, but they came too late to be copied: a browser lets a page
  /// do that only in the first five seconds or so after a key or a press.
  /// [RawDataGridFetch.again] copies them at once, if people press a button for it.
  late,

  /// Some of the rows couldn't be loaded. Nothing was copied or changed.
  failed,

  /// People have selected more rows than [RawDataGridFetch.rowLimit]. Nothing was
  /// copied or changed: for so many your server can write a file.
  tooMany,

  /// People have sorted, searched or copied something else since, or the grid is
  /// gone.
  cancelled,
}
