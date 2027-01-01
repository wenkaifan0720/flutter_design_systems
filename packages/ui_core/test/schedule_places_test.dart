// Where the events of a schedule stand, and what the clock does on the days on
// which it is changed.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/schedule_clock.dart';
import 'package:ui_core/src/internal/schedule_places.dart';
import 'package:ui_core/src/schedule_slot.dart';

// The time [at] on the [which]th Sunday of a month; -1 is the last.
DateTime _sunday(int year, int month, int which, Duration at) {
  final first = DateTime.utc(year, month);
  final sunday = 1 + (7 - first.weekday) % 7;
  final day = which > 0
      ? sunday + 7 * (which - 1)
      : () {
          final last = DateTime.utc(year, month + 1, 0);
          return last.day - last.weekday % 7;
        }();
  return DateTime.utc(year, month, day).add(at);
}

Duration _h(num hours) => Duration(minutes: (hours * 60).round());

ScheduleClock _zone(
  num standard,
  num summer, {
  required DateTime Function(int year) begins,
  required DateTime Function(int year) ends,
}) => ScheduleClock((utc) {
  final from = begins(utc.year), to = ends(utc.year);
  final isSummer = from.isBefore(to)
      ? !utc.isBefore(from) && utc.isBefore(to)
      : !utc.isBefore(from) || utc.isBefore(to);
  return _h(isSummer ? summer : standard);
});

ScheduleClock _europe(num standard) => _zone(
  standard,
  standard + 1,
  begins: (year) => _sunday(year, 3, -1, _h(1)),
  ends: (year) => _sunday(year, 10, -1, _h(1)),
);

final _zones = <String, ScheduleClock>{
  'Lisbon': _europe(0),
  'Berlin': _europe(1),
  'New York': _zone(
    -5,
    -4,
    begins: (year) => _sunday(year, 3, 2, _h(7)),
    ends: (year) => _sunday(year, 11, 1, _h(6)),
  ),
  // By half an hour.
  'Lord Howe': _zone(
    10.5,
    11,
    begins: (year) => _sunday(year, 10, 1, _h(2 - 10.5)),
    ends: (year) => _sunday(year, 4, 1, _h(2 - 11)),
  ),
  // At midnight: a day that begins at one o'clock.
  'Santiago': _zone(
    -4,
    -3,
    begins: (year) => _sunday(year, 9, 1, _h(4)),
    ends: (year) => _sunday(year, 4, 1, _h(3)),
  ),
  'Kathmandu': ScheduleClock((utc) => _h(5.75)),
};

ScheduleItem<String> _item(
  String name,
  DateTime from,
  DateTime to, [
  ScheduleClock? clock,
]) => ScheduleItem(name, RawScheduleSlot(from, to), clock ?? _plain);

final _plain = ScheduleClock((utc) => Duration.zero);

final _monday = DateTime.utc(2027, 1, 4);

DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(2027, 1, 4 + day, hour, minute);

/// Pieces of Monday named a, b, c … from hours such as (9, 10.5).
List<SchedulePiece<String>> _pieces(List<(num, num)> times) => [
  for (final (i, (from, to)) in times.indexed)
    _item(
      String.fromCharCode(97 + i),
      _monday.add(_h(from)),
      _monday.add(_h(to)),
    ).on(_monday)!,
];

/// Each place as "a 0/3" or "a 0+2/3", and "bcd" for what is together.
List<String> _told(List<SchedulePlace<String>> places) => [
  for (final place in places)
    '${place.pieces.map((piece) => piece.item.data).join()} '
        '${place.column}${place.span > 1 ? '+${place.span}' : ''}/'
        '${place.columns}',
]..sort();

void main() {
  group('the clock', () {
    for (final MapEntry(key: name, value: clock) in _zones.entries) {
      test('in $name shows each moment of two years, and finds it again', () {
        final end = DateTime.utc(2028);
        for (
          var moment = DateTime.utc(2026);
          moment.isBefore(end);
          moment = moment.add(const Duration(minutes: 15))
        ) {
          final wall = clock.wallOf(moment);
          expect(clock.momentOf(wall, near: moment), moment);
          expect(clock.momentsOf(wall), contains(moment));
        }
      });

      test('in $name has days of their real length', () {
        for (
          var day = DateTime.utc(2026);
          day.year < 2028;
          day = addWallDays(day, 1)
        ) {
          final real = clock
              .momentOf(addWallDays(day, 1))
              .difference(clock.momentOf(day))
              .inMinutes;
          final out = clock.leftOutOn(day), twice = clock.twiceOn(day);
          expect(
            minutesOfDay -
                (out == null ? 0 : out.to - out.from) +
                (twice == null ? 0 : twice.to - twice.from),
            real,
            reason: '$day',
          );
        }
      });
    }

    final berlin = _zones['Berlin']!;
    final spring = DateTime.utc(2027, 3, 28);
    final autumn = DateTime.utc(2027, 10, 31);

    test('knows the hour that is left out, and the one that comes twice', () {
      expect(berlin.leftOutOn(spring), (from: 120, to: 180));
      expect(berlin.twiceOn(spring), isNull);
      expect(berlin.twiceOn(autumn), (from: 120, to: 180));
      expect(_zones['Lord Howe']!.leftOutOn(DateTime.utc(2027, 10, 3)), (
        from: 120,
        to: 150,
      ));
      expect(_zones['Santiago']!.leftOutOn(DateTime.utc(2027, 9, 5)), (
        from: 0,
        to: 60,
      ));
      expect(_zones['Santiago']!.twiceOn(DateTime.utc(2027, 4, 3)), (
        from: 23 * 60,
        to: minutesOfDay,
      ));
      expect(_zones['Santiago']!.twiceOn(DateTime.utc(2027, 4, 4)), isNull);
    });

    test('puts a time that is left out at the end of that hour', () {
      final moment = berlin.momentOf(spring.add(_h(2.5)));
      expect(berlin.wallOf(moment), spring.add(_h(3)));
      expect(berlin.wallOfEnd(moment), spring.add(_h(2)));
    });

    List<String> walk(
      ScheduleClock clock,
      DateTime from,
      int steps, {
      required bool forward,
    }) {
      var moment = clock.momentOf(from);
      return [
        for (var i = 0; i < steps; i++)
          () {
            moment = clock.step(moment, 15, forward: forward);
            return clock.wallOf(moment).toIso8601String().substring(11, 16);
          }(),
      ];
    }

    test('steps by quarters of an hour, from any minute', () {
      expect(walk(_plain, _at(0, 9, 7), 2, forward: true), ['09:15', '09:30']);
      expect(walk(_plain, _at(0, 9, 7), 2, forward: false), ['09:00', '08:45']);
      expect(walk(_plain, _at(0), 1, forward: false), ['23:45']);
    });

    test('steps over the hour that is left out, both ways', () {
      expect(walk(berlin, spring.add(_h(1.5)), 3, forward: true), [
        '01:45',
        '03:00',
        '03:15',
      ]);
      expect(walk(berlin, spring.add(_h(3.25)), 3, forward: false), [
        '03:00',
        '01:45',
        '01:30',
      ]);
    });

    test('goes once through the hour that comes twice', () {
      expect(walk(berlin, autumn.add(_h(1.75)), 6, forward: true), [
        '02:00',
        '02:15',
        '02:30',
        '02:45',
        '03:00',
        '03:15',
      ]);
      expect(walk(berlin, autumn.add(_h(3)), 5, forward: false), [
        '02:45',
        '02:30',
        '02:15',
        '02:00',
        '01:45',
      ]);
    });

    test('keeps the time of day over days', () {
      final before = berlin.momentOf(DateTime.utc(2027, 3, 27, 9));
      final after = berlin.addDays(before, 1);
      expect(berlin.wallOf(after), DateTime.utc(2027, 3, 28, 9));
      expect(after.difference(before), _h(23));
    });
  });

  group('the days of an event', () {
    test('one over midnight has a piece on each', () {
      final item = _item('a', _at(0, 23), _at(1, 1));
      expect(item.isBar, isFalse);
      final first = item.on(_at(0))!, second = item.on(_at(1))!;
      expect((first.from, first.to), (23 * 60, minutesOfDay));
      expect((first.startsBefore, first.endsAfter), (false, true));
      expect((second.from, second.to), (0, 60));
      expect((second.startsBefore, second.endsAfter), (true, false));
      expect(item.on(_at(2)), isNull);
    });

    test('one that ends at midnight is on one day', () {
      final item = _item('a', _at(0, 22), _at(1));
      expect(item.lastDay, _at(0));
      expect(item.on(_at(0))!.to, minutesOfDay);
      expect(item.on(_at(1)), isNull);
    });

    test('24 hours and more are a bar', () {
      expect(_item('a', _at(0, 9), _at(1, 9)).isBar, isTrue);
      expect(_item('a', _at(0, 9), _at(1, 8, 59)).isBar, isFalse);
    });

    test('a whole day is the same day everywhere, also one of 23 hours', () {
      for (final clock in _zones.values) {
        final item = ScheduleItem(
          'a',
          RawScheduleSlot.allDay(DateTime(2027, 3, 27), DateTime(2027, 3, 28)),
          clock,
        );
        expect(item.isBar, isTrue);
        expect(item.firstDay, DateTime.utc(2027, 3, 27));
        expect(item.lastDay, DateTime.utc(2027, 3, 28));
      }
    });

    test('a reminder lasts nothing and is there', () {
      final piece = _item('a', _at(0), _at(0)).on(_at(0))!;
      expect((piece.from, piece.to), (0, 0));
    });

    test('when the clock changes it is drawn by the clock', () {
      final berlin = _zones['Berlin']!;
      SchedulePiece<String> piece(DateTime from, Duration length) {
        final start = from;
        final item = ScheduleItem(
          'a',
          RawScheduleSlot(start, start.add(length)),
          berlin,
        );
        return item.on(item.firstDay)!;
      }

      // One hour over the one that is left out, and one that ends there.
      final spring = piece(DateTime.utc(2027, 3, 28, 0, 30), _h(1));
      expect((spring.from, spring.to), (90, 210));
      final until = piece(DateTime.utc(2027, 3, 28, 0, 30), _h(0.5));
      expect((until.from, until.to), (90, 120));
      // From 2:45 to 2:15 by the clock, half an hour later.
      final autumn = piece(DateTime.utc(2027, 10, 31, 0, 45), _h(0.5));
      expect((autumn.from, autumn.to), (165, 180));
      // From 2:10 to 2:30, which is an hour and twenty minutes.
      final long = piece(
        DateTime.utc(2027, 10, 31, 0, 10),
        const Duration(minutes: 80),
      );
      expect((long.from, long.to), (130, 180));
    });
  });

  group('beside each other', () {
    test('share the width, and grow into what is free', () {
      // As on the page: a workshop, a call, an interview, a review.
      expect(
        _told(
          placeBeside(_pieces([(9, 11.5), (9.5, 10.5), (10, 11), (11, 12.5)])),
        ),
        ['a 0/3', 'b 1/3', 'c 2/3', 'd 1+2/3'],
      );
      expect(_told(placeBeside(_pieces([(9, 10), (9, 12), (10.5, 12)]))), [
        'a 1/2',
        'b 0/2',
        'c 1/2',
      ]);
    });

    test('one after the other has the whole width', () {
      expect(_told(placeBeside(_pieces([(9, 10), (10, 11)]))), [
        'a 0/1',
        'b 0/1',
      ]);
    });

    test('a short one counts as high as it is drawn', () {
      final pieces = _pieces([(9, 9.25), (9.25, 10), (23.9, 24)]);
      expect(_told(placeBeside(pieces)), ['a 0/1', 'b 0/1', 'c 0/1']);
      final places = placeBeside(pieces, least: 30);
      expect(_told(places), ['a 0/2', 'b 1/2', 'c 0/1']);
      // No room below midnight.
      expect((places.last.from, places.last.to), (minutesOfDay - 30, 1440));
    });

    test('what has no room is together in the last column', () {
      final places = placeBeside(
        _pieces([(9, 12), (9, 11), (9, 10), (9.5, 10.5), (11, 12)]),
        most: 2,
      );
      expect(_told(places), ['a 0/2', 'bcd 1/2', 'e 1/2']);
      final more = places.singleWhere((place) => place.isMore);
      expect((more.from, more.to), (9 * 60, 11 * 60));
    });

    test('never cover each other, and none is lost', () {
      final random = Random(7);
      for (var day = 0; day < 1000; day++) {
        final pieces = _pieces([
          for (var i = random.nextInt(18); i >= 0; i--)
            () {
              final from = random.nextInt(95) / 4;
              return (from, min(24, from + random.nextInt(20) / 4));
            }(),
        ]);
        final least = 1 + random.nextInt(40), most = 2 + random.nextInt(6);
        final places = placeBeside(pieces, least: least, most: most);
        expect(places.expand((place) => place.pieces).toSet(), pieces.toSet());
        expect(
          places.fold(0, (n, place) => n + place.pieces.length),
          pieces.length,
        );
        for (final a in places) {
          expect(a.columns, lessThanOrEqualTo(most));
          expect(a.column + a.span, lessThanOrEqualTo(a.columns));
          expect(a.to - a.from, greaterThanOrEqualTo(least));
          // As wide as it can be: something is in the column after it.
          var atEdge = a.column + a.span == a.columns;
          for (final b in places) {
            if (identical(a, b) || a.from >= b.to || b.from >= a.to) continue;
            expect(a.columns, b.columns);
            expect(
              a.column + a.span <= b.column || b.column + b.span <= a.column,
              isTrue,
            );
            atEdge |= b.column == a.column + a.span;
          }
          expect(atEdge, isTrue);
        }
      }
    });
  });

  group('in lines', () {
    List<String> told(ScheduleLines<String> lines) => [
      for (final bar in lines.bars)
        '${bar.startsBefore ? '<' : ''}${bar.item.data} '
            '${bar.line}: ${bar.first}-${bar.last}${bar.endsAfter ? '>' : ''}',
    ]..sort();

    ScheduleItem<String> days(String name, int first, int last) => ScheduleItem(
      name,
      RawScheduleSlot.allDay(
        DateTime(2027, 1, 4 + first),
        DateTime(2027, 1, 4 + last),
      ),
      _plain,
    );

    final week = [for (var i = 0; i < 7; i++) _at(i)];

    test('the long ones are at the top, and say where they go on', () {
      final lines = placeInLines([
        _item('call', _at(1, 9), _at(1, 10)),
        days('fair', 1, 2),
        days('holiday', -3, 1),
        days('trip', 5, 9),
      ], week);
      expect(told(lines), [
        '<holiday 0: 0-1',
        'call 2: 1-1',
        'fair 1: 1-2',
        'trip 0: 5-6>',
      ]);
      expect(lines.count, 3);
    });

    test('a day with too much says how many more', () {
      final lines = placeInLines(
        [
          days('a', 0, 2),
          days('b', 0, 1),
          _item('c', _at(1, 9), _at(1, 10)),
          _item('d', _at(1, 11), _at(1, 12)),
          _item('e', _at(4, 11), _at(4, 12)),
        ],
        week,
        most: 2,
      );
      // b is in the last line, which Tuesday needs to say "3 more".
      expect(told(lines), ['a 0: 0-2', 'b 1: 0-0>', 'e 0: 4-4']);
      expect(
        [for (final day in lines.hidden) day.length],
        [0, 3, 0, 0, 0, 0, 0],
      );
    });

    test('days that are left out are passed over', () {
      final working = daysOfWeek(
        _monday,
        DateTime.monday,
        weekdays: {
          for (var day = DateTime.monday; day <= DateTime.friday; day++) day,
        },
      );
      expect(working, hasLength(5));
      expect(told(placeInLines([days('a', 4, 8), days('b', 5, 6)], working)), [
        'a 0: 4-4>',
      ]);
    });
  });

  group('the index', () {
    test('finds what a plain search finds, on every day', () {
      final random = Random(3);
      final items = [
        for (var i = 0; i < 400; i++)
          () {
            final from = _monday.add(Duration(minutes: random.nextInt(200000)));
            final length = random.nextInt(
              random.nextInt(10) == 0 ? 20000 : 300,
            );
            return _item('$i', from, from.add(Duration(minutes: length)));
          }(),
      ];
      final index = ScheduleIndex(items);
      bool isOn(ScheduleItem<String> item, DateTime day) =>
          item.on(day) != null;
      final days = [for (var i = -3; i < 160; i++) _at(i)];
      for (final (i, day) in days.indexed) {
        expect(
          index.between(day, day).toSet(),
          items.where((item) => isOn(item, day)).toSet(),
        );
        for (final forward in [true, false]) {
          final others = forward
              ? days.skip(i + 1)
              : days.take(i).toList().reversed;
          expect(
            index.dayWithEvents(day, forward: forward),
            others
                .where((day) => items.any((item) => isOn(item, day)))
                .firstOrNull,
            reason: '$day $forward',
          );
        }
      }
    });
  });

  test('free times lie between the events, and break at the working hours', () {
    final pieces = _pieces([(9, 9.25), (9.25, 10), (9.5, 11), (16.9, 18)]);
    expect(freeBetween(pieces, breaks: [9 * 60, 17 * 60]), [
      (from: 0, to: 540),
      (from: 660, to: 1014),
      (from: 1080, to: 1440),
    ]);
    expect(freeBetween(<SchedulePiece<String>>[]), [(from: 0, to: 1440)]);
  });

  test('a month has whole weeks from the first day of the week', () {
    final feb = weeksOfMonth(DateTime.utc(2027, 2, 10), DateTime.monday);
    expect(feb, hasLength(4));
    expect(feb.first.first, DateTime.utc(2027, 2));
    expect(
      weeksOfMonth(DateTime.utc(2027, 2, 10), DateTime.sunday).first.first,
      DateTime.utc(2027, 1, 31),
    );
    expect(weeksOfMonth(DateTime.utc(2027, 5), DateTime.monday), hasLength(6));
  });

  test('a slot of whole days counts both days', () {
    final slot = RawScheduleSlot.allDay(
      DateTime(2027, 3, 27, 15),
      DateTime(2027, 3, 28, 9),
    );
    expect(slot.start, DateTime(2027, 3, 27));
    expect(slot.end, DateTime(2027, 3, 29));
    expect(slot.lastDay, DateTime(2027, 3, 28));
    expect(
      slot,
      RawScheduleSlot.allDay(DateTime(2027, 3, 27), DateTime(2027, 3, 28)),
    );
    expect(
      () => RawScheduleSlot(DateTime(2027, 1, 2), DateTime(2027)),
      throwsAssertionError,
    );
  });
}
