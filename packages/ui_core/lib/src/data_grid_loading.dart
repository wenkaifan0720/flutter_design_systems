import 'package:flutter/foundation.dart';

import 'data_grid.dart';
import 'data_table.dart';
import 'money.dart';

/// Some of the rows that a server or a database has, which a [RawDataGrid] asks
/// for ([RawDataGridController.lazy]): [count] of them from [first] on, in the
/// order of [sortColumn], among those that [query] finds and that are in the [group].
/// With a [groupColumn] it asks for groups of them.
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
    this.groupColumn,
    this.group = const {},
  });

  /// The place of the first row, from 0.
  final int first;

  /// How many rows to answer with: as many as `rowsPerLoad` of the controller says, or
  /// up to 1,000 when people copy many. Fewer will do if the answer has a
  /// [RawDataGridResponse.rowCount]: the grid asks for the rest. 0 after people have
  /// changed rows, if there are [RawDataGridResponse.totals]: it asks only for these.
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

  /// The id of the column whose groups are asked for, from
  /// [RawDataGridController.groupBy]: answer with [RawDataGridResponse.groups]. Null:
  /// answer with rows.
  final String? groupColumn;

  /// What the rows share, or the groups, by the ids of the columns: the value of the
  /// group they are in, and of the one that is in. Empty if they are in none.
  final Map<String, Object?> group;

  @override
  String toString() =>
      'RawDataGridRequest($count from $first'
      '${query.isEmpty ? '' : ', "$query"'}'
      '${sortColumn == null ? '' : ', $sortColumn ${sortDirection.name}'}'
      '${groupColumn == null ? '' : ', groups by $groupColumn'}'
      '${group.isEmpty ? '' : ', in $group'})';
}

/// The answer to a [RawDataGridRequest].
///
/// {@category Data display}
@immutable
class RawDataGridResponse<R extends Object> {
  /// An answer with [rows].
  const RawDataGridResponse({required this.rows, this.rowCount, this.totals})
    : groups = null;

  /// An answer to a request with a [RawDataGridRequest.groupColumn]: all [groups],
  /// in their order. Where there may be thousands, give only those that were asked for,
  /// and [groupCount].
  const RawDataGridResponse.groups(
    List<RawDataGridGroup> this.groups, {
    int? groupCount,
    this.totals,
  }) : rows = const [],
       rowCount = groupCount;

  /// The rows that were asked for, in their order.
  final List<R> rows;

  /// The groups, if these were asked for.
  final List<RawDataGridGroup>? groups;

  /// What all rows add up to that the query finds, for the last line of the grid: by
  /// the ids of their columns ([RawDataGridColumn.hasTotal]), a [num], a [RawMoney] or
  /// several in a list. Null keeps what an answer before said.
  final Map<String, Object?>? totals;

  /// How many rows or groups there are in all. Leave it out if the server doesn't know:
  /// then the grid asks for more until fewer rows come than it asked for.
  final int? rowCount;

  @override
  String toString() =>
      'RawDataGridResponse(${groups == null ? rows.length : '${groups!.length} groups'}'
      ' of ${rowCount ?? 'an unknown number'})';
}

/// A group of rows that a server has: [RawDataGridResponse.groups].
///
/// ```dart
/// RawDataGridController<Uri>.lazy(
///   rowKey: (server) => server,
///   groupBy: const ['country'],
///   load: (request) async {
///     if (request.groupColumn == null) {
///       final country = request.group['country']! as String;
///       return RawDataGridResponse(
///         rows: await serversIn(country, request.first),
///       );
///     }
///     return RawDataGridResponse.groups([
///       for (final (:code, :name, :count) in await countServers())
///         RawDataGridGroup(code, label: name, rowCount: count),
///     ]);
///   },
///   columns: columns,
/// )
/// ```
///
/// {@category Data display}
@immutable
class RawDataGridGroup {
  /// The rows that share [value].
  const RawDataGridGroup(
    this.value, {
    required this.rowCount,
    this.totals = const {},
    this.label,
  });

  /// What they share, which comes back in [RawDataGridRequest.group].
  final Object? value;

  /// How many rows are in it.
  final int rowCount;

  /// What they add up to, as [RawDataGridResponse.totals].
  final Map<String, Object?> totals;

  /// What people read, such as a name where the [value] is an id. Null: the value, as its
  /// column writes it.
  final String? label;

  @override
  String toString() => 'RawDataGridGroup(${label ?? value}, $rowCount rows)';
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

/// What people should know after they pasted into a [RawDataGrid], copied rows that
/// weren't loaded or changed some that weren't saved, in the reader's language:
/// for a toast, in [RawDataGrid.onMessage].
///
/// {@category Data display}
@immutable
class RawDataGridMessage {
  /// Made by the grid.
  const RawDataGridMessage({
    required this.text,
    required this.kind,
    this.actionLabel,
    this.onAction,
    this.done,
  });

  /// The text, such as "Not saved: At most 12 hours a day".
  final String text;

  /// What kind it is, for an icon or a colour.
  final RawDataGridMessageKind kind;

  /// The label of its button, such as "Edit" or "Try again"; null without one.
  final String? actionLabel;

  /// Called for that button; null without one.
  final VoidCallback? onAction;

  /// Ends once the text isn't true any more, such as when a value that wasn't saved
  /// is mended. Then take the toast away if it is still there. Null: it goes as your
  /// others do.
  ///
  /// The next message comes before this one ends, so that a toast can take the place
  /// of another.
  final Future<void>? done;

  @override
  String toString() => 'RawDataGridMessage(${kind.name}: "$text")';
}

/// What kind of message a [RawDataGridMessage] is.
///
/// {@category Data display}
enum RawDataGridMessageKind {
  /// Rows are on their way, for what people want to do with them. Show it until it is
  /// [RawDataGridMessage.done].
  loading,

  /// The rows are there, and people can copy them with the button.
  info,

  /// The cells are copied.
  success,

  /// Something was left out, or there are too many rows.
  warning,

  /// Something couldn't be loaded or saved.
  error,
}

/// The answer to changes that a [RawDataGrid] saves: [RawDataGridController.lazy].
///
/// {@category Data display}
@immutable
class RawDataGridSaved<R extends Object> {
  /// All are saved as they are, other than those [refused].
  const RawDataGridSaved({this.rows = const [], this.refused = const {}});

  /// The rows as the server has them now, where that isn't what people typed, such as
  /// with a new amount. Others that changed along with them can be here too.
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
