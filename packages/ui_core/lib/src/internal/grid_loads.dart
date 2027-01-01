// The rows of a data grid that a server or a database has: which ones to ask for,
// and when.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Loads [count] rows from [first] on, which come after the row [after]. Without
/// a `total` nobody knows how many there are.
typedef GridLoad<R> = FutureOr<({List<R> rows, int? total})> Function(
  int first,
  int count,
  R? after,
);

/// Rows that are loaded in parts, as people come to them.
class GridLoads<R extends Object> {
  /// Asks with [_load], and calls [_changed] when something else is to be shown.
  GridLoads({
    required this._load,
    required this._keyOf,
    required this.perPart,
    required this._changed,
  }) : assert(perPart > 0);

  final GridLoad<R> _load;
  final Object Function(R row) _keyOf;
  final void Function() _changed;

  /// How many rows are asked for at once.
  final int perPart;

  // Who scrolls past a part isn't at it for so long.
  static const _patience = Duration(milliseconds: 100);
  // Where answers come sooner, as from a database on the device, it costs nothing
  // to ask for all that people scroll past.
  static const _quick = Duration(milliseconds: 20);
  // So long nobody misses what isn't there.
  static const _noticed = Duration(milliseconds: 100);
  // How long the rows from before a search or a sort stay for the new ones, and
  // how long people stop while they type.
  static const _lingering = Duration(milliseconds: 300),
      _typing = Duration(milliseconds: 200);
  static const _atOnce = 2;
  // How many rows are asked for at once where people want many.
  static const _many = 1000;

  // By the place of the part. The old ones are shown where no new one has come.
  final _parts = <int, List<R>>{}, _old = <int, List<R>>{};
  final _failed = <int, Object>{};
  // Several parts of one request have the same one.
  final _running = <int, _Request<R>>{};
  int get _requests => _running.values.toSet().length;
  // Since when the parts are wanted that haven't been asked for.
  final _since = <int, Timer>{};
  final _places = <Object, int>{};
  Timer? _linger, _pause;
  // What is asked in one round isn't an answer in the next.
  int _round = 0;
  // How often there were others, or in another order.
  int _order = 0;
  Completer<void>? _news;
  int _first = 0, _last = 0;
  int? _total;
  // What an answer said in this round.
  int? _told;
  // Whether what is asked for now is, because rows had moved.
  bool _repeats = false;
  bool _isQuick = false;

  /// How many rows there are, as far as anybody knows: with one part more than
  /// have come, if there may be others.
  int get length => _length;
  late int _length = perPart;

  /// Whether [length] is what there is.
  bool get isCounted => _total != null;

  /// Whether answers take so long that people want to know that they have to wait.
  bool get isSlow => _isSlow;
  bool _isSlow = false;

  /// The row at [index]; null while it isn't there.
  R? rowAt(int index) {
    R? of(Map<int, List<R>> parts) =>
        parts[index ~/ perPart]?.elementAtOrNull(index % perPart);
    return index < 0 || index >= _length ? null : of(_parts) ?? of(_old);
  }

  // The same, without those that are to be asked for anew: they may stand elsewhere
  // by now.
  R? _newAt(int index) => index < _length
      ? _parts[index ~/ perPart]?.elementAtOrNull(index % perPart)
      : null;

  /// Whether some of the rows from [first] to [last] aren't there, and will be in
  /// a moment.
  bool isComing(int first, int last) {
    if (!_isQuick) return false;
    for (var i = first; i <= last; i++) {
      if (rowAt(i) == null && errorAt(i) == null) return true;
    }
    return false;
  }

  /// Why some rows couldn't be loaded; null while all could.
  Object? get error => _failed.values.firstOrNull;

  /// Why the row at [index] isn't there, if it couldn't be loaded.
  Object? errorAt(int index) =>
      rowAt(index) == null ? _failed[index ~/ perPart] : null;

  /// Where the row with [key] is; null if it isn't there.
  int? placeOf(Object? key) => switch (_places[key]) {
    final place?
        when switch (rowAt(place)) {
          final row? => _keyOf(row) == key,
          null => false,
        } =>
      place,
    _ => null,
  };

  /// The rows that are there, in their order.
  List<R> get rows => [
    for (final part in {..._old.keys, ..._parts.keys}.toList()..sort())
      for (var i = 0; i < perPart; i++) ?rowAt(part * perPart + i),
  ];

  /// People see the rows from [first] to [last].
  void see(int first, int last) {
    _first = first;
    _last = last;
    // Who comes back to what failed gets another try.
    final around = _around.toSet();
    _failed.removeWhere((part, _) => !around.contains(part));
    _plan();
  }

  // The parts that people see, and then those a screen further on and back.
  Iterable<int> get _around sync* {
    final seen = _last - _first + 1;
    for (final (first, last) in [
      (_first, _last),
      (_last + 1, _last + seen),
      (_first - seen, _first - 1),
    ]) {
      final end = math.min(last, _length - 1);
      for (var i = math.max(0, first) ~/ perPart; i * perPart <= end; i++) {
        yield i;
      }
    }
  }

  // Whether something is missing in a part that can be asked for now.
  bool _lacks(int part) {
    if (_running.containsKey(part) || _failed.containsKey(part)) return false;
    final there = _parts[part]?.length ?? 0, first = part * perPart + there;
    return _total == null
        ? there < perPart && (first == 0 || rowAt(first - 1) != null)
        : there < perPart && first < _total!;
  }

  void _plan({bool now = false}) {
    if (_pause?.isActive ?? false) return;
    final wanted = {
      for (final part in _around)
        if (_lacks(part)) part,
    };
    _since.removeWhere((part, timer) {
      if (wanted.contains(part)) return false;
      timer.cancel();
      return true;
    });
    now = now || _isQuick || _parts.isEmpty;
    for (final part in wanted) {
      final since = _since[part] ??= Timer(_patience, _plan);
      if ((now || !since.isActive) && _requests < _atOnce) _ask(part);
    }
  }

  void _ask(int part, {int parts = 1}) {
    if (!_lacks(part)) return;
    for (var i = part; i < part + parts; i++) {
      _since.remove(i)?.cancel();
    }
    final first = part * perPart + (_parts[part]?.length ?? 0),
        count = (part + parts) * perPart - first,
        round = _round,
        request = _Request<R>(repeats: _repeats);
    try {
      final answer = _load(first, count, rowAt(first - 1));
      if (answer is! Future<({List<R> rows, int? total})>) {
        _isQuick = true;
        _isSlow = false;
        return _put(first, count, answer, request);
      }
      final quick = Timer(_quick, () {
            if (!_isQuick) return;
            _isQuick = false;
            _changed();
          }),
          noticed = Timer(_noticed, () {
            if (_isSlow) return;
            _isSlow = true;
            _changed();
          });
      request.timers.addAll([quick, noticed]);
      for (var i = part; i < part + parts; i++) {
        _running[i] = request;
      }
      answer.then(
        (answer) {
          if (round != _round) return;
          if (quick.isActive) _isQuick = true;
          if (noticed.isActive) _isSlow = false;
          _stop(part);
          _put(first, count, answer, request);
        },
        onError: (Object error, StackTrace stack) {
          if (round != _round) return;
          _stop(part);
          _fail(first, count, error, stack);
        },
      );
    } catch (error, stack) {
      _fail(first, count, error, stack);
    }
  }

  void _stop(int part) {
    // With the other parts of its request it may have stopped already.
    final request = _running[part];
    _running.removeWhere((_, other) => other == request);
    for (final timer in request?.timers ?? const <Timer>[]) {
      timer.cancel();
    }
  }

  void _put(
    int first,
    int count,
    ({List<R> rows, int? total}) answer,
    _Request<R> request,
  ) {
    final rows = [
          for (final row in answer.rows.take(count))
            request.newer[_keyOf(row)] ?? row,
        ],
        end = first + rows.length,
        total = answer.total ?? (rows.length < count ? end : null);
    if (rows.isEmpty && first < (total ?? 0)) {
      final error = StateError(
        'An answer says that there are $total rows, and has none from $first on.',
      );
      return _fail(first, count, error, StackTrace.current);
    }
    _letGo();
    // Somebody has added rows or taken some away, when there are others than before
    // or one comes twice.
    final haveMoved =
        answer.total != null && _told != null && answer.total != _told ||
        rows.indexed.any((row) {
          final place = _places[_keyOf(row.$2)];
          return place != null &&
              place != first + row.$1 &&
              switch (_newAt(place)) {
                final other? => _keyOf(other) == _keyOf(row.$2),
                null => false,
              };
        });
    _told = answer.total ?? _told;
    _parts[first ~/ perPart] ??= [];
    for (final (i, row) in rows.indexed) {
      (_parts[(first + i) ~/ perPart] ??= []).add(row);
      _places[_keyOf(row)] = first + i;
    }
    _total = total ?? ((_total ?? 0) > end ? _total : null);
    _measure();
    // Once more for what people see now. Where rows never rest, the answer to that
    // would be another reason, and is none.
    if (haveMoved && !request.repeats) {
      again(repeats: true);
    } else {
      _plan();
    }
    if (_running.isEmpty) _repeats = false;
    _tell();
    _changed();
  }

  void _fail(int first, int count, Object error, StackTrace stack) {
    _letGo();
    for (var i = first ~/ perPart; i * perPart < first + count; i++) {
      _failed[i] = error;
    }
    _plan();
    if (_running.isEmpty) _repeats = false;
    _tell();
    _changed();
    // A fault in the code of the app, and not in the connection.
    if (error is Error) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'ui_core',
          context: ErrorDescription(
            'while the rows of a data grid were loaded',
          ),
        ),
      );
    }
  }

  /// Puts [row] in the place of the one with its key, if that is loaded. Requests on
  /// their way may have read an older one.
  void replace(R row) {
    final key = _keyOf(row), place = _places[key];
    for (final request in _running.values) {
      request.newer[key] = row;
    }
    if (place == null) return;
    for (final parts in [_old, _parts]) {
      final part = parts[place ~/ perPart], i = place % perPart;
      if (part != null && i < part.length && _keyOf(part[i]) == key) {
        part[i] = row;
      }
    }
  }

  void _tell() {
    _news?.complete();
    _news = null;
  }

  /// How many of the rows from [first] to [last] aren't there, or may stand elsewhere
  /// by now.
  int missing(int first, int last) {
    var count = 0;
    for (var i = first; i <= last && (_total == null || i < _total!); i++) {
      if (_newAt(i) == null) count++;
    }
    return count;
  }

  /// Loads those of the rows from [first] to [last] that aren't there, and is true
  /// once all are. False: they couldn't be loaded. Null: by now there are others,
  /// or in another order.
  Future<bool?> fetch(int first, int last) async {
    final order = _order, from = first ~/ perPart;
    _failed.removeWhere((part, _) => part >= from && part <= last ~/ perPart);
    while (order == _order) {
      final end = math.min(last, (_total ?? last + 1) - 1);
      final lacking = [
        for (var i = from; i * perPart <= end; i++)
          if (_newAt(math.min(end, (i + 1) * perPart - 1)) == null) i,
      ];
      if (lacking.isEmpty) return true;
      if (lacking.any(_failed.containsKey)) {
        // Only people who see these rows are asked to try again there.
        final around = _around.toSet();
        _failed.removeWhere((part, _) => !around.contains(part));
        return false;
      }
      final there = _parts[lacking.first]?.length;
      for (var i = 0; i < lacking.length && _requests < _atOnce;) {
        final part = lacking[i];
        var parts = 1;
        // Where nobody knows how many there are, fewer than asked for would be
        // the last ones: then no more are asked for than always.
        while (isCounted &&
            (parts + 1) * perPart <= _many &&
            i + parts < lacking.length &&
            lacking[i + parts] == part + parts &&
            !_running.containsKey(part + parts) &&
            (_parts[part + parts]?.isEmpty ?? true)) {
          parts++;
        }
        _ask(part, parts: parts);
        i += parts;
      }
      if (_running.isNotEmpty) {
        await (_news ??= Completer()).future;
      } else if (_parts[lacking.first]?.length == there &&
          !_failed.containsKey(lacking.first)) {
        // Nobody knows the row before it, which others are asked for by.
        return false;
      }
    }
    return null;
  }

  void _measure() {
    if (_total case final total?) {
      _length = total;
      return;
    }
    var part = 0;
    while ((_parts[part] ?? _old[part])?.length == perPart) {
      part++;
    }
    _length =
        part * perPart + ((_parts[part] ?? _old[part])?.length ?? 0) + perPart;
  }

  /// Asks for all rows anew. With [fromTop] they are others, or in another order,
  /// and people see the first ones. [waits] while people type.
  void again({bool fromTop = false, bool waits = false, bool repeats = false}) {
    _repeats = repeats;
    if (fromTop) _order++;
    _stopAll();
    _told = null;
    _old.addAll(_parts);
    _parts.clear();
    _failed.clear();
    if (waits && !_isQuick) _pause = Timer(_typing, _plan);
    if (fromTop) {
      _last -= _first;
      _first = 0;
      _places.clear();
      _linger = Timer(
        _lingering + (_pause == null ? Duration.zero : _typing),
        () {
          _letGo();
          _changed();
        },
      );
    }
    _plan(now: true);
  }

  // The rows from before a search or a sort go, all at once.
  void _letGo() {
    if (_linger == null) return;
    _linger!.cancel();
    _linger = null;
    _old.clear();
    _measure();
  }

  /// Asks once more for what couldn't be loaded.
  void retry() {
    _failed.clear();
    _plan(now: true);
    _changed();
  }

  void _stopAll() {
    _round++;
    _running.keys.toList().forEach(_stop);
    for (final timer in _since.values) {
      timer.cancel();
    }
    _since.clear();
    _pause?.cancel();
    _pause = null;
    _linger?.cancel();
    _linger = null;
    _tell();
  }

  /// Answers that are still on their way don't count any more.
  void dispose() {
    _order++;
    _stopAll();
  }
}

// What is asked for at once.
class _Request<R> {
  _Request({required this.repeats});

  // Whether it was asked because rows had moved.
  final bool repeats;
  final timers = <Timer>[];
  // Rows that are newer than its answer, by their keys.
  final newer = <Object, R>{};
}
