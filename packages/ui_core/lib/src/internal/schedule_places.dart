/// Where the events of a schedule stand: which days they are on, beside which
/// others, in which line, and what is free between them. Plain Dart. Inside
/// ui_core; not exported.
library;

import 'dart:math' as math;

import '../schedule_slot.dart';
import 'schedule_clock.dart';

// The web counts time in milliseconds.
const _breath = Duration(milliseconds: 1);

/// The minutes of a day by the clock on the wall.
const minutesOfDay = 24 * 60;

/// An event on the clock on the wall.
class ScheduleItem<T> {
  /// Places [slot] by [clock].
  factory ScheduleItem(T data, RawScheduleSlot slot, ScheduleClock clock) {
    if (slot.isAllDay) {
      return ScheduleItem._(
        data,
        slot,
        wallDay(slot.firstDay),
        addWallDays(wallDay(slot.lastDay), 1),
      );
    }
    final from = clock.wallOf(slot.start);
    final duration = slot.duration;
    if (duration <= Duration.zero) {
      return ScheduleItem._(data, slot, from, from);
    }
    var to = clock.wallOfEnd(slot.end);
    // The clock went back under it: it covers the hour that came twice.
    if (to.difference(from) < duration) {
      final day = wallDay(to.subtract(_breath));
      final twice = day.add(Duration(minutes: clock.twiceOn(day)?.to ?? 0));
      if (to.isBefore(twice)) to = twice;
    }
    return ScheduleItem._(data, slot, from, to);
  }

  const ScheduleItem._(this.data, this.slot, this.from, this.to);

  /// The app's event.
  final T data;

  /// Its place in time.
  final RawScheduleSlot slot;

  /// When it begins and ends on the wall.
  final DateTime from, to;

  /// Whether it stands in the row of whole days: one of 24 hours or more.
  bool get isBar =>
      slot.isAllDay || to.difference(from) >= const Duration(days: 1);

  /// The first and the last day it is on. One that ends at midnight isn't on the
  /// day that begins there.
  DateTime get firstDay => wallDay(from);

  /// See [firstDay].
  DateTime get lastDay => to == from ? firstDay : wallDay(to.subtract(_breath));

  /// Its piece on [day], or null if it isn't on it.
  SchedulePiece<T>? on(DateTime day) {
    if (day.isBefore(firstDay) || day.isAfter(lastDay)) return null;
    final starts = day == firstDay, ends = day == lastDay;
    return SchedulePiece(
      this,
      day: day,
      from: starts ? from.difference(day).inMinutes : 0,
      to: ends ? to.difference(day).inMinutes : minutesOfDay,
      startsBefore: !starts,
      endsAfter: !ends,
    );
  }
}

/// What one sees of an event on one day, in minutes from midnight.
class SchedulePiece<T> {
  /// The piece of [item] on [day].
  const SchedulePiece(
    this.item, {
    required this.day,
    required this.from,
    required this.to,
    this.startsBefore = false,
    this.endsAfter = false,
  });

  /// The event.
  final ScheduleItem<T> item;

  /// The day.
  final DateTime day;

  /// Its first and its last minute.
  final int from, to;

  /// Whether it goes on before this day, or after it.
  final bool startsBefore, endsAfter;
}

/// All events of a schedule, to be asked for those of some days.
class ScheduleIndex<T> {
  /// Sorts [items] once.
  ScheduleIndex(Iterable<ScheduleItem<T>> items) {
    final sorted = [...items.indexed]
      ..sort((a, b) {
        final by = a.$2.from.compareTo(b.$2.from);
        if (by != 0) return by;
        // Of two that begin together, the longer one first.
        final longer = b.$2.to.compareTo(a.$2.to);
        return longer != 0 ? longer : a.$1.compareTo(b.$1);
      });
    for (final (_, item) in sorted) {
      final last = item.lastDay;
      _items.add(item);
      _lastDays.add(
        _lastDays.isEmpty || last.isAfter(_lastDays.last)
            ? last
            : _lastDays.last,
      );
    }
  }

  final List<ScheduleItem<T>> _items = [];

  // The last day of any event up to each.
  final List<DateTime> _lastDays = [];

  /// How many there are.
  int get length => _items.length;

  /// Those on any day from [first] to [last], in the order of their beginning.
  List<ScheduleItem<T>> between(DateTime first, DateTime last) {
    final end = addWallDays(last, 1);
    final found = <ScheduleItem<T>>[];
    for (var i = _firstFrom(end) - 1; i >= 0; i--) {
      if (_lastDays[i].isBefore(first)) break;
      final item = _items[i];
      if (!item.lastDay.isBefore(first)) found.add(item);
    }
    return found.reversed.toList();
  }

  // The place of the first one that begins at [time] or after it.
  int _firstFrom(DateTime time) {
    var low = 0, high = _items.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      _items[middle].from.isBefore(time) ? low = middle + 1 : high = middle;
    }
    return low;
  }

  /// Every day with an event, from the first.
  List<DateTime> get days => {
    for (final item in _items)
      for (
        var day = item.firstDay;
        !day.isAfter(item.lastDay);
        day = addWallDays(day, 1)
      )
        day,
  }.toList()..sort();

  /// The next day after [day] with an event, or the last one before it; null if
  /// there is none.
  DateTime? dayWithEvents(DateTime day, {required bool forward}) {
    final beside = addWallDays(day, forward ? 1 : -1);
    final i = _firstFrom(forward ? beside : day) - 1;
    if (!forward) {
      if (i < 0) return null;
      final last = _lastDays[i];
      return last.isBefore(beside) ? last : beside;
    }
    if (i >= 0 && !_lastDays[i].isBefore(beside)) return beside;
    return i + 1 < _items.length ? _items[i + 1].firstDay : null;
  }
}

/// A piece in its column beside others, or what there is no room for.
class SchedulePlace<T> {
  /// In [column] of [columns], over [span] of them.
  const SchedulePlace(
    this.pieces, {
    required this.from,
    required this.to,
    required this.column,
    required this.columns,
    this.span = 1,
  });

  /// The event, or several that had no room.
  final List<SchedulePiece<T>> pieces;

  /// What it covers, in minutes.
  final int from, to;

  /// Which column it begins in, of how many, and over how many it goes.
  final int column, columns, span;

  /// Whether it says "12 more".
  bool get isMore => pieces.length > 1;
}

/// Puts the [pieces] of one day beside each other, each as wide as it can be.
///
/// One that is shorter than [least] minutes counts as long as that, as it is
/// drawn. Beside each other stand at most [most]; the others are together in the
/// last column.
List<SchedulePlace<T>> placeBeside<T>(
  List<SchedulePiece<T>> pieces, {
  int least = 1,
  int most = 1000,
}) {
  assert(most >= 2, 'One event and "more" need two columns.');
  // At the end of the day there is no room below.
  int startOf(SchedulePiece<T> piece) =>
      math.max(0, math.min(piece.from, minutesOfDay - least));
  int endOf(SchedulePiece<T> piece) =>
      math.max(piece.to, startOf(piece) + least);
  final sorted = [...pieces.indexed]
    ..sort((a, b) {
      final by = startOf(a.$2).compareTo(startOf(b.$2));
      if (by != 0) return by;
      final longer = endOf(b.$2).compareTo(endOf(a.$2));
      return longer != 0 ? longer : a.$1.compareTo(b.$1);
    });
  final places = <SchedulePlace<T>>[];
  var columns = <List<SchedulePlace<T>>>[];
  var end = 0;

  void close() {
    if (columns.isEmpty) return;
    if (columns.length > most) columns = _foldLast(columns, most);
    for (final (at, column) in columns.indexed) {
      for (final place in column) {
        var span = 1;
        while (at + span < columns.length &&
            !columns[at + span].any(
              (other) => other.from < place.to && place.from < other.to,
            )) {
          span++;
        }
        places.add(
          SchedulePlace(
            place.pieces,
            from: place.from,
            to: place.to,
            column: at,
            columns: columns.length,
            span: span,
          ),
        );
      }
    }
    columns = [];
  }

  for (final (_, piece) in sorted) {
    final from = startOf(piece);
    if (columns.isNotEmpty && from >= end) close();
    final place = SchedulePlace<T>(
      [piece],
      from: from,
      to: endOf(piece),
      column: 0,
      columns: 1,
    );
    end = columns.isEmpty ? place.to : math.max(end, place.to);
    final free = columns.indexWhere((column) => column.last.to <= from);
    free < 0 ? columns.add([place]) : columns[free].add(place);
  }
  close();
  return places;
}

// Leaves [most] columns: those from the last on are one, in which events at the
// same time are together.
List<List<SchedulePlace<T>>> _foldLast<T>(
  List<List<SchedulePlace<T>>> columns,
  int most,
) {
  final rest =
      [
        for (final (i, column) in columns.indexed.skip(most - 1))
          for (final place in column) (i, place),
      ]..sort((a, b) {
        final by = a.$2.from.compareTo(b.$2.from);
        return by != 0 ? by : a.$1.compareTo(b.$1);
      });
  final together = <SchedulePlace<T>>[];
  for (final (_, place) in rest) {
    final last = together.lastOrNull;
    if (last == null || place.from >= last.to) {
      together.add(place);
      continue;
    }
    together.last = SchedulePlace(
      [...last.pieces, ...place.pieces],
      from: last.from,
      to: math.max(last.to, place.to),
      column: 0,
      columns: 1,
    );
  }
  return [...columns.take(most - 1), together];
}

/// An event in a line that goes over days, such as in a week of a month.
class ScheduleBar<T> {
  /// In [line], from the day [first] to the day [last].
  const ScheduleBar(
    this.item, {
    required this.line,
    required this.first,
    required this.last,
    required this.startsBefore,
    required this.endsAfter,
  });

  /// The event.
  final ScheduleItem<T> item;

  /// Which line it is in, from the top.
  final int line;

  /// The days it goes over, counted from the first of the row.
  final int first, last;

  /// Whether it goes on before [first], or after [last].
  final bool startsBefore, endsAfter;
}

/// The lines of a row of days.
class ScheduleLines<T> {
  const ScheduleLines._(this.bars, this.hidden, this.count);

  /// What is shown.
  final List<ScheduleBar<T>> bars;

  /// For each day the events that have no line there: "3 more".
  final List<List<ScheduleItem<T>>> hidden;

  /// How many lines all events would take.
  final int count;
}

/// Puts [items] in lines over the [days] of a row, which follow each other but
/// may leave out some, such as a weekend.
///
/// The long ones are at the top. With more than [most] lines, the last one says
/// how many more there are on a day.
ScheduleLines<T> placeInLines<T>(
  List<ScheduleItem<T>> items,
  List<DateTime> days, {
  int? most,
}) {
  assert(most == null || most >= 1, 'At least one line.');
  final onDays = <({ScheduleItem<T> item, int first, int last, int order})>[];
  for (final (order, item) in items.indexed) {
    final first = days.indexWhere((day) => !day.isBefore(item.firstDay));
    final last = days.lastIndexWhere((day) => !day.isAfter(item.lastDay));
    if (first < 0 || last < first) continue;
    onDays.add((item: item, first: first, last: last, order: order));
  }
  onDays.sort((a, b) {
    var by = a.first.compareTo(b.first);
    if (by == 0) by = b.last.compareTo(a.last);
    if (by == 0) by = (a.item.isBar ? 0 : 1) - (b.item.isBar ? 0 : 1);
    if (by == 0) by = a.item.from.compareTo(b.item.from);
    return by != 0 ? by : a.order.compareTo(b.order);
  });

  // The last day taken in each line.
  final lines = <int>[];
  final placed = [
    for (final bar in onDays)
      () {
        var line = lines.indexWhere((last) => last < bar.first);
        if (line < 0) {
          line = lines.length;
          lines.add(bar.last);
        } else {
          lines[line] = bar.last;
        }
        return (bar: bar, line: line);
      }(),
  ];

  // On a day with too much, the last line is for "more".
  final full = List.filled(days.length, false);
  if (most != null) {
    for (final (:bar, :line) in placed) {
      if (line >= most) full.fillRange(bar.first, bar.last + 1, true);
    }
  }
  final bars = <ScheduleBar<T>>[];
  final hidden = [for (final _ in days) <ScheduleItem<T>>[]];
  for (final (:bar, :line) in placed) {
    final item = bar.item;
    int? from;
    for (var day = bar.first; day <= bar.last + 1; day++) {
      final shows =
          day <= bar.last &&
          (most == null || line < most - 1 || (line == most - 1 && !full[day]));
      if (shows) {
        from ??= day;
        continue;
      }
      if (day <= bar.last) hidden[day].add(item);
      if (from == null) continue;
      bars.add(
        ScheduleBar(
          item,
          line: line,
          first: from,
          last: day - 1,
          startsBefore: item.firstDay.isBefore(days[from]),
          endsAfter: item.lastDay.isAfter(days[day - 1]),
        ),
      );
      from = null;
    }
  }
  return ScheduleLines._(bars, hidden, lines.length);
}

/// The free times of a day between [pieces], in minutes, none shorter than
/// [least] and broken at each of [breaks], such as where working hours begin.
List<({int from, int to})> freeBetween<T>(
  Iterable<SchedulePiece<T>> pieces, {
  int least = 15,
  List<int> breaks = const [],
}) {
  final edges = {0, ...breaks, minutesOfDay}.toList()..sort();
  final sorted = pieces.toList()..sort((a, b) => a.from.compareTo(b.from));
  final free = <({int from, int to})>[];
  for (var i = 0; i + 1 < edges.length; i++) {
    final end = edges[i + 1];
    var at = edges[i];
    for (final piece in sorted) {
      if (piece.to <= at) continue;
      if (piece.from >= end) break;
      if (piece.from - at >= least) free.add((from: at, to: piece.from));
      at = piece.to;
    }
    if (end - at >= least) free.add((from: at, to: end));
  }
  return free;
}

/// The days of the week round [day] that begins on [firstWeekday], all seven or
/// only those in [weekdays].
List<DateTime> daysOfWeek(
  DateTime day,
  int firstWeekday, {
  Set<int>? weekdays,
}) {
  final first = addWallDays(day, -((day.weekday - firstWeekday) % 7));
  return [
    for (var i = 0; i < 7; i++)
      if (addWallDays(first, i) case final next
          when weekdays == null || weekdays.contains(next.weekday))
        next,
  ];
}

/// The weeks of the month of [day], whole ones: four to six.
List<List<DateTime>> weeksOfMonth(DateTime day, int firstWeekday) {
  final last = DateTime.utc(day.year, day.month + 1, 0);
  final weeks = [daysOfWeek(DateTime.utc(day.year, day.month), firstWeekday)];
  while (weeks.last.last.isBefore(last)) {
    weeks.add(daysOfWeek(addWallDays(weeks.last.last, 1), firstWeekday));
  }
  return weeks;
}
