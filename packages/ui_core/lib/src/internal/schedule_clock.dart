/// The clock of a schedule: which time a clock on the wall shows at a moment, and
/// which moment a time on the wall is. Plain Dart. Inside ui_core; not exported.
///
/// A time on the wall is a [DateTime] in UTC that isn't a moment: only its year
/// to its minute count. All its days have 24 hours, so places are counted in it.
library;

/// The day of [wall], or of any date, at midnight on the wall.
DateTime wallDay(DateTime wall) =>
    DateTime.utc(wall.year, wall.month, wall.day);

/// The day [days] after [day].
DateTime addWallDays(DateTime day, int days) =>
    DateTime.utc(day.year, day.month, day.day + days);

/// How many days [to] is after [from].
int wallDaysBetween(DateTime from, DateTime to) =>
    wallDay(to).difference(wallDay(from)).inDays;

/// The clock on the wall of one time zone.
class ScheduleClock {
  /// A clock that is ahead of UTC by [offsetAt] at each moment.
  const ScheduleClock(this.offsetAt);

  /// The device's own clock.
  const ScheduleClock.device() : offsetAt = _device;

  static Duration _device(DateTime utc) => utc.toLocal().timeZoneOffset;

  /// How far the clock is ahead at a moment in UTC.
  final Duration Function(DateTime utc) offsetAt;

  // The web counts time in milliseconds.
  static const _breath = Duration(milliseconds: 1);

  /// What the clock shows at [moment].
  DateTime wallOf(DateTime moment) {
    final utc = moment.toUtc();
    return utc.add(offsetAt(utc));
  }

  /// What it shows at the end of something that ends at [moment]: midnight is
  /// the end of its day, and where the clock jumps it is the time before.
  DateTime wallOfEnd(DateTime moment) =>
      wallOf(moment.subtract(_breath)).add(_breath);

  /// The moments, in UTC, at which the clock shows [wall]: one, two in the hour
  /// that comes twice, none in the hour that is left out.
  List<DateTime> momentsOf(DateTime wall) {
    final (before, after) = _around(wall);
    return [
      // The clock was further ahead the first time.
      for (final offset in before == after ? [before] : [before, after])
        if (offsetAt(wall.subtract(offset)) == offset) wall.subtract(offset),
    ]..sort();
  }

  // A clock isn't changed twice within two days.
  (Duration, Duration) _around(DateTime wall) => (
    offsetAt(wall.subtract(const Duration(days: 1, hours: 2))),
    offsetAt(wall.add(const Duration(days: 1, hours: 2))),
  );

  /// The moment, in UTC, at which the clock shows [wall]: of two, the one nearer
  /// to [near], or the first. In the hour that is left out it is the moment of
  /// the jump, which is where that hour ends.
  DateTime momentOf(DateTime wall, {DateTime? near}) {
    final moments = momentsOf(wall);
    if (moments.isEmpty) return _jump(wall);
    if (near == null || moments.length == 1) return moments.first;
    final first = near.difference(moments.first).abs();
    return first <= near.difference(moments.last).abs()
        ? moments.first
        : moments.last;
  }

  // The moment at which the clock leaves [wall] out.
  DateTime _jump(DateTime wall) {
    final (before, after) = _around(wall);
    var early = wall.subtract(after);
    var late = wall.subtract(before);
    // [early] is before the jump, [late] is not.
    while (late.difference(early) > _breath) {
      final middle = early.add(late.difference(early) ~/ 2);
      offsetAt(middle) == before ? early = middle : late = middle;
    }
    return late;
  }

  /// The times that the clock leaves out on [day], in minutes from midnight:
  /// 120 to 180 on a day of 23 hours. Null on any other day.
  ({int from, int to})? leftOutOn(DateTime day) {
    final (before, after) = _change(day);
    if (after <= before) return null;
    final jump = _lastBefore(day, before, after);
    return _within(day, jump.add(before), jump.add(after));
  }

  /// The times that come twice on [day], in minutes from midnight: 60 to 120, or
  /// 120 to 180, on a day of 25 hours. Null on any other day.
  ({int from, int to})? twiceOn(DateTime day) {
    final (before, after) = _change(day);
    if (after >= before) return null;
    final jump = _lastBefore(day, before, after);
    return _within(day, jump.add(after), jump.add(before));
  }

  // How far the clock is ahead before the day and after it.
  (Duration, Duration) _change(DateTime day) {
    final here = offsetAt(day);
    return (
      offsetAt(day.subtract(here + const Duration(hours: 1))),
      offsetAt(day.subtract(here).add(const Duration(hours: 25))),
    );
  }

  // The moment of the change round [day].
  DateTime _lastBefore(DateTime day, Duration before, Duration after) {
    final here = offsetAt(day);
    var early = day.subtract(here + const Duration(hours: 1));
    var late = day.subtract(here).add(const Duration(hours: 25));
    while (late.difference(early) > _breath) {
      final middle = early.add(late.difference(early) ~/ 2);
      offsetAt(middle) == before ? early = middle : late = middle;
    }
    return late;
  }

  ({int from, int to})? _within(DateTime day, DateTime from, DateTime to) {
    final first = from.difference(day).inMinutes.clamp(0, 1440);
    final last = to.difference(day).inMinutes.clamp(0, 1440);
    return first == last ? null : (from: first, to: last);
  }

  /// The moment one step after [moment], or before it, where steps are counted
  /// from midnight by the clock: 9:07 goes to 9:15 and to 9:00. It passes over
  /// an hour that is left out.
  DateTime step(DateTime moment, int minutes, {required bool forward}) {
    final wall = wallOf(moment);
    final day = wallDay(wall);
    final at = wall.difference(day);
    final step = Duration(minutes: minutes);
    final whole = at.inMicroseconds ~/ step.inMicroseconds;
    final on = step * whole == at;
    var next = day.add(step * (forward || !on ? whole : whole - 1));
    if (forward) next = next.add(step);
    while (!forward && momentsOf(next).isEmpty) {
      next = next.subtract(step);
    }
    return momentOf(next, near: moment);
  }

  /// The moment [days] days after [moment] at the same time by the clock.
  DateTime addDays(DateTime moment, int days) {
    final wall = wallOf(moment);
    return momentOf(
      addWallDays(wall, days).add(wall.difference(wallDay(wall))),
      near: moment.add(Duration(days: days)),
    );
  }
}
