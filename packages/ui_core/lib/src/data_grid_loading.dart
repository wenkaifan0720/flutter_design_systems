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

/// The answer to changes that a [RawDataGrid] saves: [RawDataGridController.lazy].
///
/// {@category Data display}
@immutable
class RawDataGridSaved<R extends Object> {
  /// All are saved as they are, other than those [refused].
  const RawDataGridSaved({this.rows = const [], this.refused = const {}});

  /// The rows as the server has them now, where that isn't what people typed, such as
  /// with a new amount, or with others that changed along with them. The grid puts
  /// them in by their keys.
  final List<R> rows;

  /// The changes that weren't saved, by the `rowKey` of their row, each with the
  /// reason for people to read.
  final Map<Object, String> refused;

  @override
  String toString() =>
      'RawDataGridSaved(${rows.length} rows, ${refused.length} refused)';
}

/// A change that wasn't saved, in the callback `onRefused` of a [RawDataGrid].
///
/// {@category Data display}
@immutable
class RawDataGridRefusal<R extends Object> {
  /// Made by the grid.
  const RawDataGridRefusal({
    required this.change,
    required this.errorText,
    required this.settled,
    this.error,
    this.edit,
  });

  /// The row as it still is, and as people wanted it.
  final RawDataGridChange<R> change;

  /// Why, for people to read: the server's reason, or that it isn't saved.
  final String errorText;

  /// What `save` threw, such as without a connection: then
  /// [RawDataGridController.retry] saves it once more. Null if the server refused it.
  final Object? error;

  /// Goes to the cell and opens it with what people typed, such as for a button that
  /// says "Edit". Null if the row isn't there, such as after another search.
  final VoidCallback? edit;

  /// Completes when the cell isn't marked any more, since people typed something else,
  /// left it as it is, or had it saved again. A message about it can go then.
  final Future<void> settled;
}
