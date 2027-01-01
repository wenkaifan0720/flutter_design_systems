// What people have changed in a data grid whose rows a server has: what is on its
// way there, and what it refused.
import 'dart:async';

import 'package:flutter/foundation.dart';

/// A row as it was before a change, and with it.
typedef GridChange<R> = ({R before, R after});

/// Why a change isn't saved: a reason from the server, or an error on the way.
typedef GridRefusal<R> = ({
  GridChange<R> change,
  String? reason,
  Object? error,
});

/// Saves changes: the rows as they are by now, and the reasons for those that were
/// refused, by their keys.
typedef GridSave<R> =
    FutureOr<({List<R> rows, Map<Object, String> refused})> Function(
      List<GridChange<R>> changes,
    );

/// Changes that are shown at once and saved after that.
class GridSaves<R extends Object> {
  /// Saves with [_save], and calls [_changed] when something else is to be shown.
  GridSaves({
    required this._save,
    required this._keyOf,
    required this._columnsOf,
    required this._carry,
    required this._loaded,
    required this._replace,
    required this._changed,
    required this._saved,
    required this._tell,
  });

  final GridSave<R> _save;
  final Object Function(R row) _keyOf;
  // The columns in which two rows say something else.
  final Set<String> Function(R a, R b) _columnsOf;
  // The row [onto] with what [from] has in these columns.
  final R Function(R onto, R from, Iterable<String> columns) _carry;
  // The row as the server has it; null if it isn't loaded.
  final R? Function(Object key) _loaded;
  final void Function(R row) _replace;
  final void Function() _changed;
  final void Function(List<GridChange<R>> changes) _saved;
  final void Function(
    List<(Object key, String? column, GridRefusal<R> refusal)>,
  )
  _tell;

  // On their way, and made since in the same rows. By the keys of the rows.
  final _running = <Object, GridChange<R>>{},
      _waiting = <Object, GridChange<R>>{};
  // By the key of the row and the column; null for a change that no column shows.
  final _refused = <Object, Map<String?, GridRefusal<R>>>{};
  // Who wants to know when a refusal is over.
  final _watched =
      <({Object key, GridRefusal<R> refusal, Completer<void> over})>[];
  bool _isDisposed = false;

  /// Completes when [refusal] stands at no cell of the row with [key] any more.
  Future<void> untilOver(Object key, GridRefusal<R> refusal) {
    final over = Completer<void>();
    _watched.add((key: key, refusal: refusal, over: over));
    return over.future;
  }

  void _update() {
    _watched.removeWhere((watched) {
      final cells = _refused[watched.key]?.values ?? const Iterable.empty();
      if (cells.contains(watched.refusal)) return false;
      watched.over.complete();
      return true;
    });
    _changed();
  }

  /// [row] with the changes that aren't saved yet.
  R shown(R row) {
    if (_running.isEmpty) return row;
    final key = _keyOf(row);
    for (final change in [_running[key], _waiting[key]]) {
      if (change != null) row = _put(change, row);
    }
    return row;
  }

  // Somebody else may have changed the row [onto] in other columns.
  R _put(GridChange<R> change, R onto) {
    if (onto == change.before) return change.after;
    final columns = _columnsOf(change.before, change.after);
    return columns.isEmpty ? change.after : _carry(onto, change.after, columns);
  }

  /// Why the server refused the last change in [column] of the row with [key].
  GridRefusal<R>? refusalOf(Object key, String column) =>
      _refused[key]?[column];

  /// People have seen to it.
  void forget(Object key, String? column) {
    final cells = _refused[key];
    if (cells?.remove(column) == null) return;
    if (cells!.isEmpty) _refused.remove(key);
    _update();
  }

  /// Shows [changes], and saves them once nothing else is on its way for the same
  /// rows.
  void change(Iterable<GridChange<R>> changes) {
    final now = <GridChange<R>>[];
    for (final change in changes) {
      if (identical(change.after, change.before)) continue;
      final key = _keyOf(change.before), loaded = _loaded(key);
      final before = loaded != null
          ? shown(loaded)
          : (_waiting[key] ?? _running[key])?.after ?? change.before;
      final after = _put(change, before), columns = _columnsOf(before, after);
      // It is so already, such as where people undo what was refused.
      if (identical(after, before) ||
          columns.isEmpty &&
              _columnsOf(change.before, change.after).isNotEmpty) {
        continue;
      }
      _forgetAll(key, columns);
      if (_running.containsKey(key)) {
        _waiting[key] = (before: _waiting[key]?.before ?? before, after: after);
      } else {
        now.add((before: before, after: after));
      }
    }
    _send(now);
    _update();
  }

  void _forgetAll(Object key, Set<String> columns) {
    final cells = _refused[key];
    if (cells == null) return;
    cells.removeWhere(
      (column, _) => column == null || columns.contains(column),
    );
    if (cells.isEmpty) _refused.remove(key);
  }

  /// Saves once more what couldn't be, other than what the server refused.
  void retry() {
    final changes = <GridChange<R>>[];
    for (final MapEntry(:key, value: cells) in _refused.entries.toList()) {
      final failed = [
        for (final cell in cells.entries)
          if (cell.value.error != null) cell,
      ];
      if (failed.isEmpty) continue;
      changes.add(_again(key, failed));
      for (final cell in failed) {
        cells.remove(cell.key);
      }
      if (cells.isEmpty) _refused.remove(key);
    }
    change(changes);
  }

  GridChange<R> _again(
    Object key,
    List<MapEntry<String?, GridRefusal<R>>> failed,
  ) {
    final before = switch (_loaded(key)) {
      final row? => shown(row),
      null => failed.first.value.change.before,
    };
    var after = before;
    for (final MapEntry(key: column, value: (:change, reason: _, error: _))
        in failed) {
      after = column == null
          ? _put(change, after)
          : _carry(after, change.after, [column]);
    }
    return (before: before, after: after);
  }

  void _send(List<GridChange<R>> changes) {
    if (changes.isEmpty) return;
    for (final change in changes) {
      _running[_keyOf(change.before)] = change;
    }
    try {
      final answer = _save(changes);
      if (answer is! Future<({List<R> rows, Map<Object, String> refused})>) {
        return _answer(changes, answer);
      }
      answer.then(
        (answer) => _answer(changes, answer),
        onError: (Object error, StackTrace stack) =>
            _fail(changes, error, stack),
      );
    } catch (error, stack) {
      _fail(changes, error, stack);
    }
  }

  void _answer(
    List<GridChange<R>> changes,
    ({List<R> rows, Map<Object, String> refused}) answer,
  ) {
    assert(() {
      final keys = {for (final change in changes) _keyOf(change.before)};
      for (final key in answer.refused.keys) {
        if (!keys.contains(key)) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: FlutterError(
                'The change of a row with the key $key was refused, and none was '
                'saved. Use the same keys as rowKey.',
              ),
              library: 'ui_core',
            ),
          );
        }
      }
      return true;
    }());
    _settle(
      changes,
      rows: answer.rows,
      refusalOf: (change) => switch (answer.refused[_keyOf(change.before)]) {
        final reason? => (change: change, reason: reason, error: null),
        null => null,
      },
    );
  }

  void _fail(List<GridChange<R>> changes, Object error, StackTrace stack) {
    _settle(
      changes,
      refusalOf: (change) => (change: change, reason: null, error: error),
    );
    // A fault in the code of the app, and not in the connection.
    if (error is Error && !_isDisposed) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'ui_core',
          context: ErrorDescription('while changes in a data grid were saved'),
        ),
      );
    }
  }

  void _settle(
    List<GridChange<R>> changes, {
    List<R> rows = const [],
    required GridRefusal<R>? Function(GridChange<R> change) refusalOf,
  }) {
    final answered = {for (final row in rows) _keyOf(row): row};
    final next = <GridChange<R>>[],
        saved = <GridChange<R>>[],
        refused = <(Object, String?, GridRefusal<R>)>[];
    for (final change in changes) {
      final key = _keyOf(change.before), refusal = refusalOf(change);
      _running.remove(key);
      final waiting = _waiting.remove(key);
      final row =
          answered[key] ??
          (refusal == null ? change.after : _loaded(key) ?? change.before);
      if (refusal == null) {
        answered[key] = row;
        saved.add((before: change.before, after: row));
      }
      if (waiting != null) {
        final after = _put(waiting, row);
        if (!identical(after, row)) next.add((before: row, after: after));
      }
      if (refusal == null) continue;
      // What people have typed since counts, and not what was refused before.
      final columns = _columnsOf(change.before, change.after),
          left = waiting == null
              ? columns
              : columns.difference(_columnsOf(waiting.before, waiting.after));
      if (columns.isNotEmpty && left.isEmpty) continue;
      final Iterable<String?> marked = left.isEmpty ? const [null] : left;
      for (final column in marked) {
        (_refused[key] ??= {})[column] = refusal;
      }
      refused.add((key, marked.first, refusal));
    }
    answered.values.forEach(_replace);
    _send(next);
    if (_isDisposed) return;
    if (saved.isNotEmpty) _saved(saved);
    _update();
    if (refused.isNotEmpty) _tell(refused);
  }

  /// Nobody is there any more to see an answer. What waits for one is still saved.
  void dispose() {
    _isDisposed = true;
    for (final watched in _watched) {
      watched.over.complete();
    }
    _watched.clear();
  }
}
