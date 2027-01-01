// The rows of a data grid that a server or a database has: which ones to ask for,
// and when, and the lines that they make with the groups they are in.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data_grid_loading.dart';

/// Loads [count] rows from [first] on, which come after the row [after], or as many
/// groups: those in the groups [within], from the outermost.
typedef GridLoad<R extends Object> = FutureOr<RawDataGridResponse<R>> Function(
  int first,
  int count,
  R? after,
  List<RawDataGridGroup> within,
);

/// A line of a grid: a row or a group, which is null where it isn't there yet.
typedef GridLine = ({
  Object key,
  Object? item,
  // The column of a group, and how many groups it is in.
  String? by,
  int depth,
});

/// Rows that are loaded a few at a time, as people come to them, in groups that they
/// open.
class GridLoads<R extends Object> {
  /// Asks with [_load], and calls [_changed] when something else is to be shown.
  GridLoads({
    required this._load,
    required this._keyOf,
    required this.perPart,
    required this._groupBy,
    required this._changed,
  }) : assert(perPart > 0);

  final GridLoad<R> _load;
  final Object Function(R row) _keyOf;
  final void Function() _changed;
  List<String> _groupBy;

  /// How many rows are asked for at once.
  final int perPart;

  // Who scrolls past a part isn't at it for so long.
  static const _patience = Duration(milliseconds: 100);
  // Where answers come sooner, as from a database on the device, it costs nothing
  // to ask for all that people scroll past.
  static const _quick = Duration(milliseconds: 20);
  // So long nobody misses what isn't there.
  static const _noticed = Duration(milliseconds: 100);
  // How long the lines from before a search or a sort stay for the new ones, and
  // how long people stop while they type.
  static const _lingering = Duration(milliseconds: 300),
      _typing = Duration(milliseconds: 200);
  // How long the totals rest where rows change all the time.
  static const _resting = Duration(seconds: 1);
  static const _atOnce = 2;
  // How many rows are asked for at once where people want many.
  static const _many = 1000;

  // What is asked for, and what is shown until enough of it has come.
  late var _now = _Tree<R>(_List(this));
  _Tree<R>? _before;
  _Tree<R> get _shown => _before ?? _now;
  Timer? _linger, _pause;

  final _running = <_Request<R>>{};
  // Since when the parts are wanted that haven't been asked for.
  final _since = <(_List<R>, int), Timer>{};
  // Lists that don't wait until people have stopped at them.
  late final _due = {_now.root};
  Completer<void>? _news;
  int _first = 0, _last = 0;
  bool _isDisposed = false;

  // The groups are closed at first, or all open, other than these.
  bool _areOpen = false;
  final _turned = <Object>{};

  bool _isQuick = false;

  /// Whether answers take so long that people want to know that they have to wait.
  bool get isSlow => _isSlow;
  bool _isSlow = false;

  /// How many lines there are, as far as anybody knows: with more than have come, if
  /// there may be others.
  int get length => _shown.length + (hasFoot ? 1 : 0);

  /// Whether [length] is what there is.
  bool get isCounted => _shown.root.total != null;

  /// Whether the last line has the totals.
  bool get hasFoot => _shown.length > 0 && _shown.hasFoot;

  /// What all rows add up to, by the ids of the columns.
  Map<String, Object?> get totals => _shown.root.totals ?? const {};

  /// The line at [index], other than the one with the totals.
  GridLine lineAt(int index) {
    final (list, place) = _shown.at(index);
    final item = list.itemAt(place);
    return (
      key: item == null ? _Absent(list, place) : list.keyOf(item),
      item: item,
      by: list.by,
      depth: list.within.length,
    );
  }

  /// The row at [index]; null while it isn't there, and for a group.
  R? rowAt(int index) {
    if (index < 0 || index >= _shown.length) return null;
    final (list, place) = _shown.at(index);
    return list.hasGroups ? null : list.itemAt(place) as R?;
  }

  /// While there are still the lines from before a search or a sort, the key of what
  /// will stand at [index]; null otherwise.
  Object? keyToCome(int index) =>
      _before == null ? null : _Absent(_now.root, index);

  /// Whether [key] is that of a row that isn't there yet.
  static bool isAbsent(Object key) => key is _Absent;

  /// Which groups the line at [index] is in, by their keys, the nearest first.
  List<Object> groupsAt(int index) {
    if (_before != null || index >= _now.length) return const [];
    return _now.at(index).$1.groups;
  }

  /// Whether some of the lines from [first] to [last] aren't there, and will be in a
  /// moment.
  bool isComing(int first, int last) {
    if (!_isQuick) return false;
    for (final (list, from, to) in _shown.within(first, last)) {
      for (var i = from; i <= to; i++) {
        if (list.itemAt(i) == null && list.errorAt(i) == null) return true;
      }
    }
    return false;
  }

  /// Why some rows couldn't be loaded; null while all could.
  Object? get error {
    for (final list in _now.lists) {
      if (list.failed.isNotEmpty) return list.failed.values.first;
    }
    return null;
  }

  /// Why the line at [index] isn't there, if it couldn't be loaded.
  Object? errorAt(int index) {
    if (index >= _shown.length) return null;
    final (list, place) = _shown.at(index);
    return list.errorAt(place);
  }

  /// Where the line with [key] is; null if it isn't there.
  int? placeOf(Object? key) {
    if (key is _Absent) {
      return key.list is _List<R>
          ? _shown.indexOf(key.list as _List<R>, key.place)
          : null;
    }
    for (final list in _shown.lists) {
      if (list.placeOf(key) case final place?) {
        return _shown.indexOf(list, place);
      }
    }
    return null;
  }

  /// The row with [key], also in a group that is closed by now.
  R? rowOf(Object key) {
    for (final list in _shown.root.all) {
      if (list.hasGroups) continue;
      if (list.placeOf(key) case final place?) return list.itemAt(place) as R?;
    }
    return null;
  }

  /// The rows that are there, in their order.
  List<R> get rows => [
    for (final list in _shown.root.all)
      if (!list.hasGroups)
        for (final (_, row) in list.items) row as R,
  ];

  /// Whether the lines of the group with [key] are shown under it.
  bool isOpen(Object key) => _areOpen != _turned.contains(key);

  /// Opens the group with [key], or closes it.
  void toggle(Object key) {
    if (!_turned.remove(key)) _turned.add(key);
    _turn();
  }

  /// Opens all groups, also those that are still to come, or closes them.
  void openAll({required bool isOpen}) {
    _areOpen = isOpen;
    _turned.clear();
    _turn();
  }

  void _turn() {
    _before?.arrange();
    _now.arrange();
    _stay();
    _due.addAll(_now.lists);
    _plan();
  }

  /// How far what people see has moved since this was called last, as others have come
  /// above it.
  int takeShift() {
    final shift = _shift;
    _shift = 0;
    return shift;
  }

  int _shift = 0;
  _End<R>? _top;

  /// People see the lines from [first] to [last].
  void see(int first, int last) {
    _first = first;
    _last = last;
    _top = _first > 0 && _first < _now.length
        ? _End(_now, _first, _last)
        : null;
    _forgive();
    _plan();
  }

  // The parts that people see, and then those a screen further on and back.
  Set<(_List<R>, int)> get _around {
    final seen = _last - _first + 1;
    return {
      for (final (first, last) in [
        (_first, _last),
        (_last + 1, _last + seen),
        (_first - seen, _first - 1),
      ])
        for (final (list, from, to) in _now.within(first, last))
          for (var i = from ~/ perPart; i * perPart <= to; i++) (list, i),
    };
  }

  // Who comes back to what failed gets another try.
  void _forgive() {
    Set<(_List<R>, int)>? around;
    for (final list in _now.lists) {
      if (list.failed.isEmpty) continue;
      around ??= _around;
      list.failed.removeWhere((part, _) => !around!.contains((list, part)));
    }
  }

  void _plan() {
    if (_isDisposed || (_pause?.isActive ?? false)) return;
    final wanted = [
      for (final (list, part) in _around)
        if (list.lacks(part)) (list, part),
    ];
    final asked = wanted.toSet();
    _since.removeWhere((part, timer) {
      if (asked.contains(part)) return false;
      timer.cancel();
      return true;
    });
    final due = _due.toSet();
    _due.clear();
    for (final part in wanted) {
      final since = _since[part] ??= Timer(_patience, _plan);
      if ((_isQuick || due.contains(part.$1) || !since.isActive) &&
          _running.length < _atOnce) {
        part.$1.ask(part.$2);
      }
    }
  }

  // Something has come, or it couldn't.
  void _came() {
    _now.arrange();
    _stay();
    _plan();
    if (_before != null && _isReady) _letGo();
    _tell();
    _rest();
    _changed();
  }

  // What people see stays where it is while others come above it.
  void _stay() {
    final top = _top;
    if (top == null) return;
    // Or the group is closed by now.
    final at = top.now ?? top.groups.map(placeOf).nonNulls.firstOrNull,
        by = (at ?? _first) - _first;
    _shift += by;
    _first += by;
    _last += by;
    _top = _first < _now.length ? _End(_now, _first, _last) : null;
  }

  // Whether what people are to see now has come.
  bool get _isReady {
    for (final (list, from, to) in _now.within(_first, _last)) {
      for (var i = from; i <= to; i++) {
        if (list.itemAt(i) == null && list.errorAt(i) == null) return false;
      }
    }
    return true;
  }

  // The lines from before a search or a sort go, all at once.
  void _letGo() {
    _linger?.cancel();
    _linger = null;
    _before = null;
  }

  void _tell() {
    _news?.complete();
    _news = null;
  }

  /// Puts [row] in the place of the one with its key, if that is loaded. Requests on
  /// their way may have read an older one.
  void replace(R row) {
    final key = _keyOf(row);
    for (final request in _running) {
      request.newer[key] = row;
    }
    for (final tree in [_now, ?_before]) {
      for (final list in tree.root.all) {
        if (!list.hasGroups) list.replace(key, row);
      }
    }
  }

  /// How many of the lines from [first] to [last] aren't there, or may stand elsewhere
  /// by now.
  int missing(int first, int last) => _now
      .within(first, last)
      .fold(0, (sum, at) => sum + at.$1.missing(at.$2, at.$3));

  /// Loads those of the lines from [first] to [last] that aren't there, and tells
  /// where these are by then. They are not there if they couldn't be loaded, and null
  /// if by now there are others, or in another order.
  Future<({bool? areThere, int first, int last})> fetch(
    int first,
    int last,
  ) async {
    final tree = _now, from = _End(tree, first, last);
    final to = _End(tree, last, last, since: first);
    while (tree == _now && !_isDisposed) {
      final (first, last) = (from.now, to.now);
      if (first == null || last == null) break;
      final lacking = tree
          .within(first, last)
          .where((at) => at.$1.missing(at.$2, at.$3) > 0)
          .firstOrNull;
      if (lacking == null) return (areThere: true, first: first, last: last);
      final areThere = await _fetch(lacking);
      if (areThere != true) {
        return (areThere: areThere, first: first, last: last);
      }
    }
    return (areThere: null, first: first, last: last);
  }

  Future<bool?> _fetch((_List<R>, int, int) lacking) async {
    final (list, first, last) = lacking;
    final from = first ~/ perPart;
    list.failed.removeWhere(
      (part, _) => part >= from && part <= last ~/ perPart,
    );
    while (!list.isOver) {
      final end = math.min(last, (list.total ?? last + 1) - 1);
      final lacking = [
        for (var i = from; i * perPart <= end; i++)
          if (list.newAt(math.min(end, (i + 1) * perPart - 1)) == null) i,
      ];
      if (lacking.isEmpty) return true;
      if (lacking.any(list.failed.containsKey)) {
        // Only people who see these rows are asked to try again there.
        _forgive();
        return false;
      }
      final there = list.parts[lacking.first]?.length;
      for (var i = 0; i < lacking.length && _running.length < _atOnce;) {
        final part = lacking[i];
        var parts = 1;
        // Where nobody knows how many there are, fewer than asked for would be
        // the last ones: then no more are asked for than always.
        while (list.total != null &&
            (parts + 1) * perPart <= _many &&
            i + parts < lacking.length &&
            lacking[i + parts] == part + parts &&
            !list.running.containsKey(part + parts) &&
            (list.parts[part + parts]?.isEmpty ?? true)) {
          parts++;
        }
        list.ask(part, parts: parts);
        i += parts;
      }
      if (_running.isNotEmpty) {
        await (_news ??= Completer()).future;
      } else if (list.parts[lacking.first]?.length == there &&
          !list.failed.containsKey(lacking.first)) {
        // Nobody knows the row before it, which others are asked for by.
        return false;
      }
    }
    return null;
  }

  /// Asks for all lines anew. Those on the screen stay until the new ones come.
  void again() {
    _pause?.cancel();
    _pause = null;
    for (final list in _now.root.all) {
      list.again();
    }
    _due.addAll(_now.lists);
    _tell();
    _plan();
  }

  /// Asks for other lines, or in another order, and people see the first ones. With
  /// [waits] it asks once they have stopped typing.
  void startOver({bool waits = false, List<String>? groupBy}) {
    final before = _shown, hasFoot = this.hasFoot;
    _groupBy = groupBy ?? _groupBy;
    _stop();
    _now = _Tree(_List(this), keepsFoot: hasFoot);
    _due
      ..clear()
      ..add(_now.root);
    _last -= _first;
    _first = _shift = 0;
    _top = null;
    _letGo();
    if (waits && !_isQuick) _pause = Timer(_typing, _plan);
    if (before.root.items.isNotEmpty) {
      _before = before;
      _linger = Timer(
        _lingering + (_pause == null ? Duration.zero : _typing),
        () {
          _letGo();
          _changed();
        },
      );
    }
    _tell();
    _plan();
  }

  /// Asks once more for what couldn't be loaded.
  void retry() {
    for (final list in _now.root.all) {
      list.failed.clear();
    }
    _due.addAll(_now.lists);
    _plan();
    if (_hasOldSums) sumAgain();
    _changed();
  }

  // What the totals are asked with, where no group is asked for.
  _Request<R>? _sums;
  Timer? _rests;
  bool _hasOldSums = false;

  bool get _isSumming =>
      _sums != null ||
      _now.root.all.any((list) => list.hasGroups && list.running.isNotEmpty);

  /// Rows have changed, and so have the numbers of their groups and the totals. Asks for
  /// these, once at a time.
  void sumAgain() {
    final root = _now.root;
    if (!root.hasGroups && root.totals == null) return;
    if (_isSumming || (_rests?.isActive ?? false)) {
      _hasOldSums = true;
      return;
    }
    _hasOldSums = false;
    if (!root.hasGroups) return _sum();
    for (final list in root.all) {
      if (!list.hasGroups) continue;
      list.again();
      _due.add(list);
    }
    _plan();
    // The totals are always in sight.
    if (root.running.isEmpty) root.ask(0);
  }

  void _sum() {
    final root = _now.root, request = _sums = _Request(repeats: true);
    void end([Map<String, Object?>? totals]) {
      if (_sums != request) return;
      _sums = null;
      _hasOldSums = _hasOldSums || totals == null;
      root.totals = totals ?? root.totals;
      if (totals == null) return;
      _rest();
      _changed();
    }

    try {
      final answer = _load(0, 0, null, const []);
      if (answer is! Future<RawDataGridResponse<R>>) return end(answer.totals);
      answer.then((answer) => end(answer.totals), onError: (_) => end());
    } catch (_) {
      end();
    }
  }

  // Rows that changed meanwhile have made the numbers old again.
  void _rest() {
    if (!_hasOldSums || _isSumming || (_rests?.isActive ?? false)) return;
    _rests = Timer(_resting, sumAgain);
  }

  void _stop() {
    for (final list in _now.root.all) {
      list.stop();
    }
    for (final timer in _since.values) {
      timer.cancel();
    }
    _since.clear();
    _pause?.cancel();
    _pause = null;
    _rests?.cancel();
    _sums = null;
    _hasOldSums = false;
  }

  /// Answers that are still on their way don't count any more.
  void dispose() {
    _isDisposed = true;
    _stop();
    _letGo();
    _tell();
  }
}

// Rows, or groups, that are beside each other.
class _List<R extends Object> {
  _List(this.grid, {this.within = const [], this.key})
    : hasGroups = within.length < grid._groupBy.length,
      by = within.length < grid._groupBy.length
          ? grid._groupBy[within.length]
          : null;

  final GridLoads<R> grid;
  // The groups that they are in, from the outermost, and the key of the last one.
  final List<RawDataGridGroup> within;
  final _GroupKey? key;
  final bool hasGroups;
  // The column of the groups.
  final String? by;

  int get perPart => grid.perPart;

  // By the place of the part. The old ones are shown where no new one has come.
  final parts = <int, List<Object>>{}, old = <int, List<Object>>{};
  final failed = <int, Object>{};
  // Several parts of one request have the same one.
  final running = <int, _Request<R>>{};
  final places = <Object, int>{};
  // What is in the groups, by their keys.
  final inside = <Object, _List<R>>{};
  // How many there are; null if nobody knows.
  int? get total => _total;
  int? _total;
  set total(int? total) {
    _total = total;
    length = _length;
  }

  // How many the line of their group says.
  int counted = 0;
  // What an answer said since all were asked for anew.
  int? told;
  Map<String, Object?>? totals;
  bool hasAnswer = false, isOver = false;
  // Whether what is asked for now is, because rows had moved.
  bool repeats = false;

  Iterable<_List<R>> get all sync* {
    yield this;
    for (final list in inside.values) {
      yield* list.all;
    }
  }

  // How many lines there are, with more than have come if there may be others.
  late int length = _length;

  int get _length {
    if (total case final total?) return total;
    // How many groups are in a group is known once it is open.
    if (!hasAnswer) return within.isEmpty ? perPart : 1;
    var part = 0;
    while ((parts[part] ?? old[part])?.length == perPart) {
      part++;
    }
    return part * perPart + ((parts[part] ?? old[part])?.length ?? 0) + perPart;
  }

  // The keys of the groups that they are in, from the innermost.
  List<Object> get groups => [
    for (var key = this.key; key != null; key = key.within) key,
  ];

  Object keyOf(Object item) => hasGroups
      ? _GroupKey(key, by!, (item as RawDataGridGroup).value)
      : grid._keyOf(item as R);

  Object? itemAt(int place) => place < 0 || place >= length
      ? null
      : newAt(place) ?? old[place ~/ perPart]?.elementAtOrNull(place % perPart);

  // The same, without those that are to be asked for anew: they may stand elsewhere
  // by now.
  Object? newAt(int place) => place < length
      ? parts[place ~/ perPart]?.elementAtOrNull(place % perPart)
      : null;

  Object? errorAt(int place) =>
      itemAt(place) == null ? failed[place ~/ perPart] : null;

  // Those that are there, with their places.
  Iterable<(int, Object)> get items sync* {
    for (final part in {...old.keys, ...parts.keys}.toList()..sort()) {
      for (var i = part * perPart; i < (part + 1) * perPart; i++) {
        if (itemAt(i) case final item?) yield (i, item);
      }
    }
  }

  int? placeOf(Object? key) => switch (places[key]) {
    final place?
        when switch (itemAt(place)) {
          final item? => keyOf(item) == key,
          null => false,
        } =>
      place,
    _ => null,
  };

  int missing(int first, int last) {
    var count = 0;
    for (var i = first; i <= last && (total == null || i < total!); i++) {
      if (newAt(i) == null) count++;
    }
    return count;
  }

  // Whether something is missing in a part that can be asked for now.
  bool lacks(int part) {
    if (running.containsKey(part) || failed.containsKey(part)) return false;
    final there = parts[part]?.length ?? 0, first = part * perPart + there;
    return total == null
        ? there < perPart && (first == 0 || itemAt(first - 1) != null)
        : there < perPart && first < total!;
  }

  void ask(int part, {int parts = 1}) {
    if (!lacks(part)) return;
    for (var i = part; i < part + parts; i++) {
      grid._since.remove((this, i))?.cancel();
    }
    final first = part * perPart + (this.parts[part]?.length ?? 0),
        count = (part + parts) * perPart - first,
        request = _Request<R>(repeats: repeats);
    try {
      final answer = grid._load(
        first,
        count,
        hasGroups ? null : itemAt(first - 1) as R?,
        within,
      );
      if (answer is! Future<RawDataGridResponse<R>>) {
        grid
          .._isQuick = true
          .._isSlow = false;
        return put(first, count, answer, request);
      }
      final quick = Timer(GridLoads._quick, () {
            if (!grid._isQuick) return;
            grid._isQuick = false;
            grid._changed();
          }),
          noticed = Timer(GridLoads._noticed, () {
            if (grid._isSlow) return;
            grid._isSlow = true;
            grid._changed();
          });
      request.timers.addAll([quick, noticed]);
      grid._running.add(request);
      for (var i = part; i < part + parts; i++) {
        running[i] = request;
      }
      answer.then(
        (answer) {
          if (request.isOver) return;
          if (quick.isActive) grid._isQuick = true;
          if (noticed.isActive) grid._isSlow = false;
          end(request);
          put(first, count, answer, request);
        },
        onError: (Object error, StackTrace stack) {
          if (request.isOver) return;
          end(request);
          fail(first, count, error, stack);
        },
      );
    } catch (error, stack) {
      fail(first, count, error, stack);
    }
  }

  void end(_Request<R> request) {
    request.isOver = true;
    running.removeWhere((_, other) => other == request);
    grid._running.remove(request);
    for (final timer in request.timers) {
      timer.cancel();
    }
  }

  void put(
    int first,
    int count,
    RawDataGridResponse<R> answer,
    _Request<R> request,
  ) {
    final List<Object>? given = hasGroups ? answer.groups : answer.rows;
    if (given == null || !hasGroups && answer.groups != null) {
      final error = StateError(
        hasGroups
            ? 'The groupColumn of a request is "$by": answer with '
                  'RawDataGridResponse.groups.'
            : 'A request has no groupColumn: answer with its rows.',
      );
      return fail(first, count, error, StackTrace.current);
    }
    // All groups at once.
    final areAll = hasGroups && answer.rowCount == null;
    if (areAll) {
      running.values.toSet().forEach(end);
      for (final map in [parts, old, failed, places]) {
        map.clear();
      }
      first = 0;
      count = given.length;
    }
    final items = [
          for (final item in given.take(count))
            hasGroups ? item : request.newer[keyOf(item)] ?? item,
        ],
        upTo = first + items.length,
        total =
            answer.rowCount ?? (areAll || items.length < count ? upTo : null);
    if (items.isEmpty && first < (total ?? 0)) {
      final error = StateError(
        'An answer says that there are $total rows, and has none from $first on.',
      );
      return fail(first, count, error, StackTrace.current);
    }
    // Somebody has added rows or taken some away, when there are others than before
    // or one comes twice.
    final haveMoved =
        !areAll &&
        (answer.rowCount != null && told != null && answer.rowCount != told ||
            items.indexed.any((item) {
              final place = places[keyOf(item.$2)];
              return place != null &&
                  place != first + item.$1 &&
                  switch (newAt(place)) {
                    final other? => keyOf(other) == keyOf(item.$2),
                    null => false,
                  };
            }));
    hasAnswer = true;
    told = answer.rowCount ?? told;
    totals = answer.totals ?? totals;
    parts[first ~/ perPart] ??= [];
    for (final (i, item) in items.indexed) {
      (parts[(first + i) ~/ perPart] ??= []).add(item);
      places[keyOf(item)] = first + i;
    }
    this.total = total ?? ((this.total ?? 0) > upTo ? this.total : null);
    // Once more for what people see now. Where rows never rest, the answer to that
    // would be another reason, and is none.
    if (haveMoved && !request.repeats) {
      again();
      repeats = true;
      grid._due.add(this);
    } else if (running.isEmpty) {
      repeats = false;
    }
    grid._came();
  }

  void fail(int first, int count, Object error, StackTrace stack) {
    for (var i = first ~/ perPart; i * perPart < first + count; i++) {
      failed[i] = error;
    }
    if (running.isEmpty) repeats = false;
    grid._came();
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

  void replace(Object key, R row) {
    final place = places[key];
    if (place == null) return;
    for (final parts in [old, parts]) {
      final part = parts[place ~/ perPart], i = place % perPart;
      if (part != null && i < part.length && keyOf(part[i]) == key) {
        part[i] = row;
      }
    }
  }

  // All are asked for anew, and stay until then.
  void again() {
    running.values.toSet().forEach(end);
    repeats = false;
    told = null;
    old.addAll(parts);
    parts.clear();
    failed.clear();
  }

  // There are others by now.
  void stop() {
    isOver = true;
    running.values.toSet().forEach(end);
    failed.clear();
  }
}

// The lines that lists make: after that of an open group come those in it.
class _Tree<R extends Object> {
  _Tree(this.root, {this._keepsFoot = false}) {
    arrange();
  }

  final _List<R> root;
  final bool _keepsFoot;

  // Lines of one list that stand one under the other.
  late List<_Run<R>> _runs;
  // The lists whose lines there are, each once.
  late List<_List<R>> lists;
  late int length;

  // The totals of other rows were there: their line stays for the new ones.
  bool get hasFoot => root.totals?.isNotEmpty ?? _keepsFoot && !root.hasAnswer;

  void arrange() {
    _runs = [];
    lists = [];
    length = 0;
    _add(root);
  }

  void _add(_List<R> list) {
    lists.add(list);
    var from = 0;
    void add(int to) {
      if (to == from) return;
      _runs.add((start: length, list: list, first: from, length: to - from));
      length += to - from;
      from = to;
    }

    if (list.hasGroups) {
      for (final (place, item) in list.items) {
        final group = item as RawDataGridGroup, key = list.keyOf(group);
        if (group.rowCount == 0 || !list.grid.isOpen(key)) continue;
        add(place + 1);
        _add(_inside(list, group, key as _GroupKey));
      }
    }
    add(list.length);
  }

  _List<R> _inside(_List<R> list, RawDataGridGroup group, _GroupKey key) {
    final before = list.inside[key];
    if (before == null) {
      final inside = _List(
        list.grid,
        within: [...list.within, group],
        key: key,
      );
      if (!inside.hasGroups) inside.total = group.rowCount;
      list.grid._due.add(inside);
      return list.inside[key] = inside..counted = group.rowCount;
    }
    // There are more in it by now, or fewer.
    if (before.counted != group.rowCount) {
      before.counted = group.rowCount;
      if (!before.hasGroups && before.total != group.rowCount) {
        before
          ..again()
          ..total = group.rowCount;
        list.grid._due.add(before);
      }
    }
    return before;
  }

  int _runAt(int index) {
    var low = 0, high = _runs.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      _runs[middle].start <= index ? low = middle : high = middle - 1;
    }
    return low;
  }

  // The list that the line at [index] is in, and its place there.
  (_List<R>, int) at(int index) {
    final (:start, :list, :first, length: _) = _runs[_runAt(index)];
    return (list, first + index - start);
  }

  // Where the line at [place] in [list] is; null if it isn't shown.
  int? indexOf(_List<R> list, int place) {
    for (final run in _runs) {
      if (run.list == list &&
          place >= run.first &&
          place < run.first + run.length) {
        return run.start + place - run.first;
      }
    }
    if (list != root || root.hasGroups) return null;
    // Up to the last one, or as far as people like where nobody knows which it is.
    return root.total == null ? place : math.min(place, length - 1);
  }

  // The lists that have the lines from [first] to [last], with the places there.
  Iterable<(_List<R>, int first, int last)> within(int first, int last) sync* {
    if (_runs.isEmpty) return;
    first = math.max(0, first);
    final runs = _runs;
    for (var i = _runAt(first); i < runs.length && runs[i].start <= last; i++) {
      final run = runs[i], by = run.first - run.start;
      // Where nobody knows how many there are, people may want all to the end.
      final end = run.list.total == null && i == runs.length - 1
          ? last
          : math.min(last, run.start + run.length - 1);
      if (end >= math.max(first, run.start)) {
        yield (run.list, math.max(first, run.start) + by, end + by);
      }
    }
  }
}

typedef _Run<R extends Object> = ({
  int start,
  _List<R> list,
  int first,
  int length,
});

// A line that stays the same one, while others come before it.
class _End<R extends Object> {
  _End(this._tree, int index, int last, {int? since}) {
    if (index >= _tree.length && _tree.root.total != null) return;
    final (list, place) = _tree.at(index);
    _list = list;
    _place = place;
    // A row beside it that is there tells by how much they have moved.
    for (final (other, from, to) in _tree.within(since ?? index, last)) {
      if (other != list) continue;
      for (var i = from; i <= to && _known == null; i++) {
        if (list.itemAt(i) case final item?) _known = (i, list.keyOf(item));
      }
    }
  }

  final _Tree<R> _tree;
  _List<R>? _list;
  int _place = 0;
  (int, Object)? _known;

  List<Object> get groups => _list?.groups ?? const [];

  // Where it is now; null if it isn't there any more.
  int? get now {
    final list = _list;
    // The line with the totals.
    if (list == null) return _tree.length;
    final by = switch (_known) {
      (final place, final key) => (list.placeOf(key) ?? place) - place,
      null => 0,
    };
    return _tree.indexOf(list, _place + by);
  }
}

// What is asked for at once.
class _Request<R> {
  _Request({required this.repeats});

  // Whether it was asked because rows had moved.
  final bool repeats;
  bool isOver = false;
  final timers = <Timer>[];
  // Rows that are newer than its answer, by their keys.
  final newer = <Object, R>{};
}

// The key of a row that isn't there yet: its place.
@immutable
class _Absent {
  const _Absent(this.list, this.place);

  final Object list;
  final int place;

  @override
  bool operator ==(Object other) =>
      other is _Absent && other.list == list && other.place == place;

  @override
  int get hashCode => Object.hash(list, place);
}

// The key of a group: what its rows share, and the group it is in.
@immutable
class _GroupKey {
  const _GroupKey(this.within, this.column, this.value);

  final _GroupKey? within;
  final String column;
  final Object? value;

  @override
  bool operator ==(Object other) =>
      other is _GroupKey &&
      other.column == column &&
      other.value == value &&
      other.within == within;

  @override
  int get hashCode => Object.hash(within, column, value);
}
