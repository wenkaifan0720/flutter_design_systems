/// Where an event of a schedule goes as it is moved or made longer. Plain Dart.
/// Inside ui_core; not exported.
library;

import '../schedule_slot.dart';
import 'schedule_clock.dart';

/// Whether [a] and [b] are the same time of the same person, also if one is in UTC
/// and the other is the device's.
bool isSameSlot(RawScheduleSlot a, RawScheduleSlot b) =>
    a.isAllDay == b.isAllDay &&
    a.start.isAtSameMomentAs(b.start) &&
    a.end.isAtSameMomentAs(b.end) &&
    a.resource == b.resource;

/// Moves slots by the clock on the wall, in steps of some minutes.
class ScheduleMoves {
  /// Moves by [clock] in steps of [step] minutes. With [isUtc] new times are in
  /// UTC, else they are the device's.
  const ScheduleMoves(this.clock, this.step, {required this.isUtc});

  /// The clock on the wall.
  final ScheduleClock clock;

  /// The minutes of a step, counted from midnight: 9:07 goes to 9:15.
  final int step;

  /// Whether new times are in UTC.
  final bool isUtc;

  Duration get _step => Duration(minutes: step);

  DateTime _asked(DateTime moment) => isUtc ? moment.toUtc() : moment.toLocal();

  /// The slot from [start] to [end], which are moments.
  RawScheduleSlot slot(DateTime start, DateTime end, [Object? resource]) =>
      RawScheduleSlot(
        _asked(start),
        _asked(end.isBefore(start) ? start : end),
        resource: resource,
      );

  /// The step nearest to [wall]; or [own], where the event is now, if that is
  /// nearer.
  DateTime nearest(DateTime wall, DateTime own) {
    final day = wallDay(wall);
    final steps = wall.difference(day).inMilliseconds / _step.inMilliseconds;
    final to = day.add(_step * steps.round());
    return own.difference(wall).abs() <= to.difference(wall).abs() ? own : to;
  }

  /// [slot] with its beginning at the time [wall]. It lasts as long as before,
  /// also over a change of the clock.
  RawScheduleSlot startingAt(
    RawScheduleSlot slot,
    DateTime wall, {
    required Object? resource,
  }) {
    final own = clock.wallOf(slot.start);
    final start = wall == own
        ? slot.start
        : clock.momentOf(wall, near: slot.start.add(wall.difference(own)));
    return _from(slot, start, resource);
  }

  RawScheduleSlot _from(
    RawScheduleSlot slot,
    DateTime start,
    Object? resource,
  ) => start == slot.start && resource == slot.resource
      ? slot
      : this.slot(start, start.add(slot.duration), resource);

  /// [slot] some [days] later, at the same time by the clock.
  RawScheduleSlot daysLater(
    RawScheduleSlot slot,
    int days, {
    required Object? resource,
  }) {
    if (days == 0 && resource == slot.resource) return slot;
    if (!slot.isAllDay) {
      return _from(
        slot,
        days == 0 ? slot.start : clock.addDays(slot.start, days),
        resource,
      );
    }
    final first = slot.firstDay, last = slot.lastDay;
    return RawScheduleSlot.allDay(
      DateTime(first.year, first.month, first.day + days),
      DateTime(last.year, last.month, last.day + days),
      resource: resource,
    );
  }

  /// [slot] with its end, or its beginning, at the time [wall]. It is a step long
  /// at least.
  RawScheduleSlot stretchedTo(
    RawScheduleSlot slot,
    DateTime wall, {
    required bool isEnd,
  }) {
    final least = slot.duration < _step ? slot.duration : _step;
    if (isEnd) {
      if (wall == clock.wallOfEnd(slot.end)) return slot;
      final end = clock.momentOf(wall, near: slot.end);
      final first = slot.start.add(least);
      return this.slot(
        slot.start,
        end.isBefore(first) ? first : end,
        slot.resource,
      );
    }
    if (wall == clock.wallOf(slot.start)) return slot;
    final start = clock.momentOf(wall, near: slot.start);
    final last = slot.end.subtract(least);
    return this.slot(
      start.isAfter(last) ? last : start,
      slot.end,
      slot.resource,
    );
  }

  /// [slot], which stands in the lines of whole days, with its last day, or its
  /// first, some [days] later. One of whole days is a day long at least; null if
  /// another would be shorter than that.
  RawScheduleSlot? stretchedBy(
    RawScheduleSlot slot,
    int days, {
    required bool isEnd,
  }) {
    if (days == 0) return slot;
    if (!slot.isAllDay) {
      final start = isEnd ? slot.start : clock.addDays(slot.start, days);
      final end = isEnd ? clock.addDays(slot.end, days) : slot.end;
      return end.difference(start) < const Duration(days: 1)
          ? null
          : this.slot(start, end, slot.resource);
    }
    final first = slot.firstDay, last = slot.lastDay;
    final to = isEnd
        ? DateTime(last.year, last.month, last.day + days)
        : DateTime(first.year, first.month, first.day + days);
    return RawScheduleSlot.allDay(
      isEnd || to.isAfter(last) ? (isEnd ? first : last) : to,
      isEnd && !to.isBefore(first) ? to : (isEnd ? first : last),
      resource: slot.resource,
    );
  }

  /// [slot] one step later, or earlier.
  RawScheduleSlot stepped(RawScheduleSlot slot, {required bool forward}) =>
      _from(
        slot,
        clock.step(slot.start, step, forward: forward),
        slot.resource,
      );

  /// [slot] with its end, or its beginning, one step later, or earlier; null if it
  /// would be shorter than a step.
  RawScheduleSlot? edgeStepped(
    RawScheduleSlot slot, {
    required bool isEnd,
    required bool forward,
  }) {
    final to = clock.step(
      isEnd ? slot.end : slot.start,
      step,
      forward: forward,
    );
    final start = isEnd ? slot.start : to, end = isEnd ? to : slot.end;
    if (isEnd != forward && end.difference(start) < _step) return null;
    return this.slot(start, end, slot.resource);
  }
}
