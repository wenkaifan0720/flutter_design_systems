/// The place of an event in time.
library;

import 'package:flutter/foundation.dart';

/// A place in time: where an event of a schedule is, where it goes when it is
/// moved, and what was drawn over free time.
///
/// An event from half past nine to eleven, and a holiday of three days:
///
/// ```dart
/// final review = RawScheduleSlot(
///   DateTime(2027, 1, 5, 9, 30),
///   DateTime(2027, 1, 5, 11),
/// );
/// final holiday = RawScheduleSlot.allDay(
///   DateTime(2027, 1, 6),
///   DateTime(2027, 1, 8),
/// );
/// ```
///
/// {@category Forms & fields}
@immutable
class RawScheduleSlot {
  /// From [start] to [end]. The end isn't part of it: one that ends at eleven
  /// leaves eleven free. With the same [start] and [end] it is a reminder, which
  /// lasts nothing.
  RawScheduleSlot(this.start, this.end, {this.resource})
    : assert(!end.isBefore(start), 'A slot ends after it starts.'),
      isAllDay = false;

  /// Whole days from [firstDay] to [lastDay], BOTH counted: a single day has the
  /// same one twice. Calendar files (iCalendar) and most servers name the day
  /// after the last instead; take one day off there.
  ///
  /// Only the dates count. They are the same days in every time zone.
  RawScheduleSlot.allDay(DateTime firstDay, DateTime lastDay, {this.resource})
    : start = DateTime(firstDay.year, firstDay.month, firstDay.day),
      end = DateTime(lastDay.year, lastDay.month, lastDay.day + 1),
      assert(
        !DateTime.utc(
          lastDay.year,
          lastDay.month,
          lastDay.day,
        ).isBefore(DateTime.utc(firstDay.year, firstDay.month, firstDay.day)),
        'The last day is not before the first.',
      ),
      isAllDay = true;

  /// When it starts. For whole days, the beginning of the first.
  final DateTime start;

  /// When it ends. For whole days, the beginning of the day after the last.
  final DateTime end;

  /// Whether it is whole days, without a time.
  final bool isAllDay;

  /// Whose it is, such as the id of a person or a room; null without one.
  final Object? resource;

  /// The day on which it starts.
  DateTime get firstDay => DateTime(start.year, start.month, start.day);

  /// The last day of it, counted with it.
  DateTime get lastDay => isAllDay
      ? DateTime(end.year, end.month, end.day - 1)
      : DateTime(end.year, end.month, end.day);

  /// How long it lasts.
  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is RawScheduleSlot &&
      other.start == start &&
      other.end == end &&
      other.isAllDay == isAllDay &&
      other.resource == resource;

  @override
  int get hashCode => Object.hash(start, end, isAllDay, resource);

  @override
  String toString() =>
      'RawScheduleSlot(${isAllDay ? '$firstDay to $lastDay, all day' : '$start to $end'}'
      '${resource == null ? '' : ', $resource'})';
}
