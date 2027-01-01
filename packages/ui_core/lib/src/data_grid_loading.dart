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

  /// How many rows to answer with. Fewer will do: the grid asks for the rest.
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
