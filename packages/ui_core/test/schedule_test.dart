import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class Booking {
  const Booking(
    this.title,
    this.start,
    this.end, {
    this.person,
    this.isAllDay = false,
  });
  final String title;
  final DateTime start, end;
  final String? person;
  final bool isAllDay;
}

DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime(2027, 1, day, hour, minute);

// The week of 3 to 9 January 2027, which begins on a Sunday.
final _week = [
  Booking('Workshop', _at(5, 9), _at(5, 11, 30), person: 'ines'),
  Booking('Call', _at(5, 9, 30), _at(5, 10, 30), person: 'ines'),
  Booking('Interview', _at(5, 10), _at(5, 11), person: 'joao'),
  Booking('Review', _at(5, 11), _at(5, 12, 30), person: 'joao'),
  Booking('Night shift', _at(6, 22), _at(7, 6), person: 'ines'),
  Booking('Reminder', _at(7, 9), _at(7, 9)),
  Booking('Fair', _at(5), _at(7), isAllDay: true),
  Booking('Holiday', _at(8), _at(8), isAllDay: true),
  Booking('Lunch', _at(8, 12), _at(8, 13)),
];

RawScheduleSlot _slotOf(Booking b) => b.isAllDay
    ? RawScheduleSlot.allDay(b.start, b.end, resource: b.person)
    : RawScheduleSlot(b.start, b.end, resource: b.person);

Widget _schedule({
  Key? key,
  RawScheduleController? controller,
  RawScheduleView view = const RawScheduleView.week(),
  List<Booking>? events,
  Booking? selected,
  ValueChanged<Booking>? onEventPressed,
  ValueChanged<RawScheduleSlot>? onCreate,
  ValueChanged<DateTime>? onDayPressed,
  ValueChanged<DateTime>? onMonthPressed,
  void Function(BuildContext, List<RawScheduleEventDetails<Booking>>)?
  onMorePressed,
  FutureOr<void> Function(RawDateRange)? onDaysChanged,
  bool hasHeader = true,
  DateTime? now,
  RawScheduleZone? zone,
  List<RawScheduleZone> zonesBeside = const [],
  int? firstWeekday,
  bool works = true,
}) => RawSchedule<Booking>(
  key: key,
  controller: controller,
  view: view,
  events: events ?? _week,
  slotOf: _slotOf,
  labelOf: (b) => b.title,
  selected: selected,
  onEventPressed: onEventPressed,
  onCreate: onCreate,
  onDayPressed: onDayPressed,
  onMonthPressed: onMonthPressed,
  onMorePressed: onMorePressed,
  onDaysChanged: onDaysChanged,
  zone: zone,
  zonesBeside: zonesBeside,
  firstWeekday: firstWeekday,
  now: () => now ?? _at(5, 10, 20),
  hourStyle: const TextStyle(fontSize: 11),
  workingHours: !works
      ? null
      : (day, _) => day.weekday > DateTime.friday
            ? null
            : const RawScheduleHours(
                RawTimeOfDay(hour: 9, minute: 0),
                RawTimeOfDay(hour: 17, minute: 30),
              ),
  headerBuilder: !hasHeader
      ? null
      : (context, header) => Row(
          children: [
            RawButton(
              onPressed: header.previous,
              builder: (_, _, _) => const Text('back '),
            ),
            RawButton(
              onPressed: header.next,
              builder: (_, _, _) => const Text('on '),
            ),
            RawButton(
              onPressed: header.showToday,
              builder: (_, _, _) => const Text('today '),
            ),
            Text(header.title),
            if (header.isLoading) const Text(' loading'),
            if (header.error case final error?) Text(' $error'),
            if (header.retry case final retry?)
              RawButton(
                onPressed: retry,
                builder: (_, _, _) => const Text('again '),
              ),
          ],
        ),
  freeBuilder: (context, free) => DecoratedBox(
    decoration: BoxDecoration(
      border: free.states.contains(WidgetState.focused)
          ? Border.all(color: const Color(0xFF0000FF), width: 2)
          : null,
    ),
  ),
  backgroundBuilder: (context, background) =>
      CustomPaint(painter: _Background(background)),
  nowBuilder: (context) =>
      const SizedBox(height: 2, child: ColoredBox(color: Color(0xFFDD0000))),
  eventBuilder: (context, event) => switch (event.form) {
    RawScheduleEventForm.mark => const Padding(
      padding: EdgeInsets.all(1),
      child: SizedBox.square(
        dimension: 4,
        child: ColoredBox(color: Color(0xFF3366CC)),
      ),
    ),
    _ => Padding(
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFCFE0FF),
          border: Border.all(
            color: event.states.contains(WidgetState.focused)
                ? const Color(0xFF0000FF)
                : const Color(0xFF88AADD),
          ),
        ),
        child: Text(
          '${event.startsBefore ? '<' : ''}${event.label} ${event.timeLabel}${event.endsAfter ? '>' : ''}',
          style: const TextStyle(fontSize: 11),
          maxLines: (event.height ?? 20) > 40 ? 3 : 1,
          overflow: TextOverflow.clip,
        ),
      ),
    ),
  },
);

class _Background extends CustomPainter {
  _Background(this.background);
  final RawScheduleBackgroundDetails background;
  @override
  void paint(Canvas canvas, Size size) {
    for (final rest in [...background.rest, ?background.leftOut]) {
      canvas.drawRect(
        Rect.fromLTRB(0, rest.top, size.width, rest.bottom),
        Paint()..color = const Color(0xFFF2F2F2),
      );
    }
    final line = Paint()..color = const Color(0xFFDDDDDD);
    for (var i = 1; i < 24; i++) {
      canvas.drawLine(
        Offset(0, i * background.hourHeight),
        Offset(size.width, i * background.hourHeight),
        line,
      );
    }
    canvas.drawLine(Offset.zero, Offset(0, size.height), line);
  }

  @override
  bool shouldRepaint(_Background old) => true;
}

/// The schedule in a window of [size] at the normal density.
Future<void> _pump(
  WidgetTester tester,
  Widget schedule, {
  Size size = const Size(1100, 700),
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    harness(schedule, textDirection: direction, textScale: scale),
  );
  await tester.pump();
}

void _nothing(Object? _) {}

Finder _event(String label) => find.textContaining(label);

/// The semantic label of what has the focus.
String? _focused() {
  final context = FocusManager.instance.primaryFocus?.context;
  final label = context
      ?.findAncestorWidgetOfExactType<RawButton>()
      ?.semanticLabel;
  return label == null ? null : _plain(label);
}

/// With plain spaces, where the language has narrow ones before AM.
String _plain(String label) =>
    label.replaceAll(String.fromCharCode(0x202F), ' ');

Finder _textWith(String text) => find.byWidgetPredicate(
  (w) => w is Text && _plain(w.data ?? '').contains(text),
);

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, [
  int times = 1,
]) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump();
  }
}

const _tab = LogicalKeyboardKey.tab,
    _up = LogicalKeyboardKey.arrowUp,
    _down = LogicalKeyboardKey.arrowDown,
    _left = LogicalKeyboardKey.arrowLeft,
    _right = LogicalKeyboardKey.arrowRight;

double _top(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical),
    )
    .position
    .pixels;

void main() {
  group('the hours', () {
    testWidgets('events stand at their time, beside others at that time', (
      tester,
    ) async {
      await _pump(tester, _schedule());
      final workshop = tester.getRect(_event('Workshop'));
      final call = tester.getRect(_event('Call'));
      final interview = tester.getRect(_event('Interview'));
      final review = tester.getRect(_event('Review'));
      final box = find
          .ancestor(of: _event('Workshop'), matching: find.byType(DecoratedBox))
          .first;
      expect(tester.getSize(box).height, 2.5 * 48 - 1);
      expect(call.top - workshop.top, 24);
      expect(interview.top - workshop.top, 48);
      expect(call.left, greaterThan(workshop.left));
      expect(interview.left, greaterThan(call.left));
      // It grows over the free column.
      expect(review.left, call.left);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: _event('Review'),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .width,
        greaterThan(tester.getSize(box).width * 1.8),
      );
    });

    testWidgets('one over midnight is on both days, whole days are on top', (
      tester,
    ) async {
      await _pump(tester, _schedule());
      expect(find.textContaining('Night shift'), findsNWidgets(2));
      expect(find.textContaining('<Night shift'), findsOne);
      final fair = tester.getRect(
        find
            .ancestor(of: _event('Fair'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(fair.bottom, lessThan(tester.getRect(_event('Workshop')).top));
      expect(
        fair.width,
        closeTo((1100 - tester.getRect(_event('Fair')).left) * 3 / 5, 4),
      );
    });

    testWidgets('opens with the working hours in sight, or with now', (
      tester,
    ) async {
      await _pump(tester, _schedule(key: const ValueKey(1)));
      expect(_top(tester), 8.5 * 48);
      await _pump(
        tester,
        _schedule(key: const ValueKey(2), now: _at(5, 23)),
        size: const Size(1100, 500),
      );
      expect(_top(tester), greaterThan(13 * 48));
      await _pump(
        tester,
        _schedule(
          key: const ValueKey(3),
          now: _at(5, 23),
          controller: _keep(RawScheduleController(date: _at(20))),
        ),
        size: const Size(1100, 500),
      );
      expect(_top(tester), 8.5 * 48);
    });

    testWidgets('builds only what is in sight', (tester) async {
      var read = 0;
      final many = [
        for (var i = 0; i < 20000; i++)
          Booking(
            'Event $i',
            _at(-4000).add(Duration(hours: 9 * i)),
            _at(-4000).add(Duration(hours: 9 * i + 1)),
          ),
      ];
      await _pump(
        tester,
        RawSchedule<Booking>(
          events: many,
          slotOf: _slotOf,
          labelOf: (b) {
            read++;
            return b.title;
          },
          now: () => _at(5, 10),
          eventBuilder: (context, event) => Text(event.label),
        ),
      );
      expect(find.textContaining('Event'), findsAtLeast(15));
      expect(read, lessThan(200));
    });

    testWidgets('many at the same time are together, and no narrower', (
      tester,
    ) async {
      List<RawScheduleEventDetails<Booking>>? opened;
      await _pump(
        tester,
        _schedule(
          events: [
            for (var i = 0; i < 50; i++)
              Booking('Talk $i', _at(5, 10), _at(5, 11)),
          ],
          onEventPressed: _nothing,
          onMorePressed: (_, events) => opened = events,
        ),
      );
      final shown = find.textContaining('Talk').evaluate().length;
      expect(shown, 2);
      await tester.tap(find.text('48 more'));
      // In their own order, and with their times.
      expect(
        [for (final event in opened!) event.label],
        [for (var i = 2; i < 50; i++) 'Talk $i'],
      );
      expect(_plain(opened!.first.timeLabel), '10:00 AM – 11:00 AM');
      expect(_plain(opened!.first.startLabel), '10:00 AM');
    });

    testWidgets('lines of whole days open and close', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _schedule(
          events: [
            for (var i = 0; i < 6; i++)
              Booking('Trip $i', _at(5), _at(6), isAllDay: true),
          ],
          onEventPressed: _nothing,
        ),
      );
      expect(find.textContaining('Trip'), findsNWidgets(2));
      expect(find.text('4 more'), findsNWidgets(2));
      await tester.tap(find.text('4 more').first);
      await tester.pump();
      expect(find.textContaining('Trip'), findsNWidgets(6));
      await tester.tap(find.text('Show less'));
      await tester.pump();
      expect(find.textContaining('Trip'), findsNWidgets(2));
      semantics.dispose();
    });

    testWidgets('a reminder is one line', (tester) async {
      await _pump(tester, _schedule());
      final box = find
          .ancestor(of: _event('Reminder'), matching: find.byType(DecoratedBox))
          .first;
      expect(tester.getSize(box).height, closeTo(23, 1));
    });

    testWidgets('the line of now goes on with the clock', (tester) async {
      var now = _at(5, 10, 20);
      final line = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == const Color(0xFFDD0000),
      );
      await _pump(tester, RawScheduleClocked(() => now));
      final first = tester.getCenter(line).dy;
      now = _at(5, 10, 50);
      await tester.pump(const Duration(minutes: 1));
      expect(tester.getCenter(line).dy - first, 24);
      // At midnight it is in the next day.
      final before = tester.getCenter(line).dx;
      now = _at(6, 0, 10);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(tester.getCenter(line).dx, greaterThan(before));
    });

    testWidgets('an event is over by that clock', (tester) async {
      var now = _at(5, 10, 20);
      await _pump(
        tester,
        RawSchedule<Booking>(
          events: _week,
          slotOf: _slotOf,
          labelOf: (b) => b.title,
          now: () => now,
          eventBuilder: (context, event) =>
              Text('${event.label} ${event.isPast ? 'past' : 'to come'}'),
        ),
      );
      expect(find.text('Call to come'), findsOne);
      expect(find.text('Fair to come'), findsOne);
      now = _at(5, 10, 30);
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Call past'), findsOne);
      expect(find.text('Interview to come'), findsOne);
      // Whole days are over when their last one is.
      now = _at(8, 0, 1);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text('Fair past'), findsOne);
      expect(find.text('Reminder past'), findsOne);
      expect(find.text('Holiday to come'), findsOne);
    });
  });

  group('turning', () {
    testWidgets('a swipe turns one week, and says which days are there', (
      tester,
    ) async {
      final days = <RawDateRange>[];
      await _pump(tester, _schedule(onDaysChanged: days.add));
      expect(days, [RawDateRange(_at(3), _at(9))]);
      await tester.fling(
        find.byType(RawSchedule<Booking>),
        const Offset(-400, 0),
        2000,
      );
      await tester.pumpAndSettle();
      expect(days.last, RawDateRange(_at(10), _at(16)));
      expect(find.textContaining('Workshop'), findsNothing);
      await tester.fling(
        find.byType(RawSchedule<Booking>),
        const Offset(400, 0),
        2000,
      );
      await tester.pumpAndSettle();
      expect(days, hasLength(3));
      expect(_event('Workshop'), findsOne);
    });

    testWidgets('from right to left the next week is at the left', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      await _pump(
        tester,
        _schedule(controller: controller),
        direction: TextDirection.rtl,
      );
      expect(
        tester.getRect(_event('Workshop')).left,
        greaterThan(tester.getRect(_event('Lunch')).left),
      );
      await tester.fling(
        find.byType(RawSchedule<Booking>),
        const Offset(400, 0),
        2000,
      );
      await tester.pumpAndSettle();
      expect(controller.date, _at(12));
    });

    testWidgets('a wheel to the side turns one page, and up and down scrolls', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      await _pump(tester, _schedule(controller: controller));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(mouse.hover(const Offset(600, 400)));
      for (final dx in [
        20.0,
        60.0,
        90.0,
        90.0,
        80.0,
        70.0,
        60.0,
        50.0,
        40.0,
        30.0,
        20.0,
        10.0,
      ]) {
        await tester.sendEventToBinding(
          mouse.scroll(
            Offset(dx, 0),
            timeStamp: Duration(milliseconds: 16 * dx.round()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(controller.date, _at(12));
      final top = _top(tester);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 50)));
      await tester.pump();
      expect(_top(tester), top + 50);
    });

    testWidgets('the header turns, and knows whether today is there', (
      tester,
    ) async {
      await _pump(tester, _schedule());
      expect(
        tester
            .widget<RawButton>(find.widgetWithText(RawButton, 'today '))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('on '));
      await tester.pump();
      await tester.tap(find.text('on '));
      await tester.pump();
      expect(find.text('January 2027'), findsOne);
      expect(find.text('Sun 17'), findsOne);
      await tester.tap(find.text('today '));
      await tester.pump();
      expect(find.text('Sun 3'), findsOne);
    });

    testWidgets('the title has both months of a week', (tester) async {
      Future<void> shows(
        String title,
        RawScheduleView view,
        DateTime date,
      ) async {
        await _pump(
          tester,
          _schedule(
            key: ValueKey((view, date)),
            view: view,
            controller: _keep(RawScheduleController(date: date)),
          ),
        );
        expect(find.text(title), findsOne, reason: '$view');
      }

      const week = RawScheduleView.week();
      await shows('January 2027', week, _at(5));
      await shows('Jan – Feb 2027', week, _at(31));
      await shows('Dec 2026 – Jan 2027', week, _at(1));
      // The head of a day says which it is.
      await shows('January 2027', const RawScheduleView.day(), _at(5));
      await shows(
        'Tue, Jan 5, 2027',
        const RawScheduleView.resources([
          RawScheduleResource('ines', label: 'Inês Duarte'),
        ]),
        _at(5),
      );
    });

    testWidgets('"All day" has one line beside the hours', (tester) async {
      await _pump(tester, _schedule());
      final label = find.text('All day');
      expect(tester.getSize(label).height, lessThan(20));
    });

    testWidgets('the hours scroll past what a phone has at its lower edge', (
      tester,
    ) async {
      Future<double> end(double edge) async {
        await _pump(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 700),
              padding: EdgeInsets.only(bottom: edge),
            ),
            child: _schedule(key: ValueKey(edge)),
          ),
          size: const Size(390, 700),
        );
        final hours = tester
            .stateList<ScrollableState>(find.byType(Scrollable))
            .firstWhere((s) => s.position.axis == Axis.vertical);
        return hours.position.maxScrollExtent;
      }

      expect(await end(34) - await end(0), 34);
    });

    testWidgets('events that come late move neither the hours nor the focus', (
      tester,
    ) async {
      final answer = Completer<void>();
      Widget schedule(List<Booking> events) => _schedule(
        events: events,
        onEventPressed: _nothing,
        onDaysChanged: (_) => answer.future,
      );
      await _pump(tester, schedule([_week.first]));
      await tester.pump();
      expect(find.text(' loading'), findsOne);
      await _press(tester, _tab, 3);
      expect(_focused(), startsWith('Workshop'));
      await tester.drag(
        find.byType(RawSchedule<Booking>),
        const Offset(0, -60),
      );
      await tester.pumpAndSettle();
      final top = _top(tester);
      await tester.pumpWidget(harness(schedule(_week)));
      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text(' loading'), findsNothing);
      expect(_focused(), startsWith('Workshop'));
      expect(_top(tester), top);
    });

    testWidgets('an event that is gone gives the focus to its neighbour', (
      tester,
    ) async {
      await _pump(
        tester,
        _schedule(onEventPressed: _nothing, hasHeader: false),
      );
      await _press(tester, _tab);
      await _press(tester, _down);
      final before = _focused();
      await tester.pumpWidget(
        harness(
          _schedule(
            events: [
              for (final b in _week)
                if (!before!.startsWith(b.title)) b,
            ],
            onEventPressed: _nothing,
            hasHeader: false,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(_focused(), isNotNull);
      expect(_focused(), isNot(before));
    });
  });

  group('keys', () {
    testWidgets('Tab reaches one place, the arrows go through a day', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: [
            Expanded(
              child: _schedule(onEventPressed: _nothing, hasHeader: false),
            ),
            RawButton(
              onPressed: () {},
              semanticLabel: 'After',
              builder: (_, _, _) => const Text('After'),
            ),
          ],
        ),
      );
      await _press(tester, _tab);
      // Now is 10:20 on Tuesday.
      expect(_focused(), startsWith('Interview'));
      await _press(tester, _up);
      expect(_focused(), startsWith('Call'));
      await _press(tester, _up);
      expect(_focused(), startsWith('Workshop'));
      await _press(tester, _up);
      expect(_focused(), 'Fair, Jan 5 to Jan 7');
      await _press(tester, _down, 9);
      expect(_focused(), 'Review, 11:00 AM to 12:30 PM');
      // Tab leaves it, and comes back to the same place.
      await _press(tester, _tab);
      expect(_focused(), 'After');
      await _press(tester, _tab);
      expect(_focused(), 'Review, 11:00 AM to 12:30 PM');
    });

    testWidgets('Tab goes on from where the mouse pressed', (tester) async {
      await _pump(
        tester,
        _schedule(
          onEventPressed: _nothing,
          onCreate: _nothing,
          hasHeader: false,
        ),
      );
      final lunch = tester.getCenter(_event('Lunch'));
      await tester.tapAt(lunch, kind: PointerDeviceKind.mouse);
      await _press(tester, _tab);
      expect(_focused(), startsWith('Lunch'));
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.tapAt(
        lunch - const Offset(0, 48),
        kind: PointerDeviceKind.mouse,
      );
      await _press(tester, _tab);
      expect(_focused(), startsWith('Free, 9:00 AM to 12:00 PM'));
    });

    testWidgets('a day without events is free all day', (tester) async {
      await _pump(
        tester,
        _schedule(
          view: const RawScheduleView.day(),
          controller: _keep(RawScheduleController(date: _at(9))),
          onCreate: _nothing,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      expect(_focused(), 'Free, All day');
    });

    testWidgets('left and right go to the next day at the same time', (
      tester,
    ) async {
      await _pump(
        tester,
        _schedule(
          onEventPressed: _nothing,
          onCreate: _nothing,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      expect(_focused(), startsWith('Interview'));
      await _press(tester, _right);
      expect(_focused(), 'Free, 9:00 AM to 5:30 PM');
      await _press(tester, _right, 2);
      expect(_focused(), 'Free, 9:00 AM to 12:00 PM');
      await _press(tester, _left, 3);
      expect(_focused(), startsWith('Interview'));
    });

    testWidgets('a long free time is there at each of its hours', (
      tester,
    ) async {
      await _pump(
        tester,
        _schedule(
          events: [
            Booking('Late', _at(5, 11, 40), _at(5, 12)),
            Booking('Lunch', _at(6, 12), _at(6, 13)),
          ],
          onEventPressed: _nothing,
          onCreate: _nothing,
          hasHeader: false,
          now: _at(5, 11, 45),
        ),
      );
      await _press(tester, _tab);
      expect(_focused(), startsWith('Late'));
      await _press(tester, _right);
      expect(_focused(), 'Free, 9:00 AM to 12:00 PM');
    });

    testWidgets('go on into the next week, and Page Down stays in the day', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      await _pump(
        tester,
        _schedule(
          controller: controller,
          events: [
            ..._week,
            Booking('Far', _at(12, 10), _at(12, 11)),
            Booking('Sunday', _at(10, 10), _at(10, 11)),
          ],
          onEventPressed: _nothing,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      await _press(tester, LogicalKeyboardKey.pageDown);
      await tester.pump();
      expect(controller.date, _at(12));
      expect(_focused(), startsWith('Far'));
      await _press(tester, LogicalKeyboardKey.pageUp);
      expect(_focused(), startsWith('Interview'));
      // Saturday has nothing, so it is Friday.
      await _press(tester, LogicalKeyboardKey.end);
      expect(_focused(), startsWith('Lunch'));
      await _press(tester, _right);
      expect(_focused(), startsWith('Sunday'));
    });

    testWidgets('Enter opens an event, and makes one in free time', (
      tester,
    ) async {
      Booking? opened;
      RawScheduleSlot? made;
      await _pump(
        tester,
        _schedule(
          onEventPressed: (b) => opened = b,
          onCreate: (slot) => made = slot,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(opened?.title, 'Interview');
      await _press(tester, _right);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(made, RawScheduleSlot(_at(6, 9), _at(6, 10)));
    });

    testWidgets('what has the focus scrolls into view', (tester) async {
      await _pump(
        tester,
        _schedule(onEventPressed: _nothing, hasHeader: false),
        size: const Size(1100, 300),
      );
      await _press(tester, _tab);
      await _press(tester, _right);
      expect(_focused(), startsWith('Night shift'));
      final night = tester.getRect(find.textContaining('Night shift').first);
      expect(night.top, inInclusiveRange(0, 300));
    });

    testWidgets('without anything to press it scrolls and turns', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      await _pump(tester, _schedule(controller: controller, hasHeader: false));
      await tester.pump();
      await _press(tester, _tab);
      final top = _top(tester);
      await _press(tester, _down);
      expect(_top(tester), top + 48);
      await _press(tester, LogicalKeyboardKey.pageDown);
      expect(controller.date, _at(12));
      await _press(tester, LogicalKeyboardKey.pageDown);
      expect(controller.date, _at(19));
    });
  });

  group('making', () {
    testWidgets('a click makes an hour, a tap does not, holding does', (
      tester,
    ) async {
      final made = <RawScheduleSlot>[];
      await _pump(
        tester,
        _schedule(onEventPressed: _nothing, onCreate: made.add),
      );
      final lunch = tester.getTopLeft(_event('Lunch'));
      // Ten past ten, two hours over lunch.
      final at = Offset(lunch.dx + 20, lunch.dy - 2 * 48 + 8);
      await tester.tapAt(at);
      expect(made, isEmpty);
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      expect(made.single, RawScheduleSlot(_at(8, 10), _at(8, 11)));
      // As far as the next event.
      await tester.tapAt(
        at + const Offset(0, 72),
        kind: PointerDeviceKind.mouse,
      );
      expect(made.last, RawScheduleSlot(_at(8, 11, 30), _at(8, 12)));
      await tester.longPressAt(at);
      expect(made, hasLength(3));
    });

    testWidgets('in another time zone it is UTC', (tester) async {
      RawScheduleSlot? made;
      await _pump(
        tester,
        _schedule(
          events: [
            Booking(
              'Call',
              DateTime.utc(2027, 1, 5, 10),
              DateTime.utc(2027, 1, 5, 11),
            ),
          ],
          now: DateTime.utc(2027, 1, 5, 4),
          zone: RawScheduleZone(
            'Kathmandu',
            offsetAt: (_) => const Duration(hours: 5, minutes: 45),
          ),
          onEventPressed: _nothing,
          onCreate: (slot) => made = slot,
        ),
      );
      expect(_textWith('3:45 PM – 4:45 PM'), findsOne);
      await tester.tapAt(
        tester.getTopLeft(_event('Call')) + const Offset(10, -36),
        kind: PointerDeviceKind.mouse,
      );
      expect(made!.start, DateTime.utc(2027, 1, 5, 9, 15));
      expect(made!.end, DateTime.utc(2027, 1, 5, 10));
    });
  });

  group('zoom', () {
    testWidgets('keeps the time under the pointer', (tester) async {
      final controller = _keep(RawScheduleController());
      await _pump(tester, _schedule(controller: controller));
      final at = tester.getTopLeft(_event('Review'));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(mouse.hover(at));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(controller.zoom, greaterThan(1.5));
      expect(tester.getTopLeft(_event('Review')).dy, closeTo(at.dy, 0.01));
      controller.zoom = 100;
      await tester.pump();
      expect(controller.zoom, RawScheduleController.maxZoom);
    });

    testWidgets('by two fingers, which scroll nothing', (tester) async {
      final controller = _keep(RawScheduleController());
      await _pump(
        tester,
        _schedule(controller: controller),
        size: const Size(390, 700),
      );
      final one = await tester.startGesture(const Offset(200, 300));
      final other = await tester.startGesture(const Offset(200, 400));
      await one.moveBy(const Offset(0, -50));
      await other.moveBy(const Offset(0, 50));
      await tester.pump();
      expect(controller.zoom, closeTo(2, 0.01));
      await one.up();
      await other.up();
      await tester.pumpAndSettle();
    });

    testWidgets('stays when the view changes, as do the hours', (tester) async {
      final controller = _keep(RawScheduleController(zoom: 2));
      await _pump(tester, _schedule(controller: controller));
      await tester.drag(
        find.byType(RawSchedule<Booking>),
        const Offset(0, -96),
      );
      await tester.pumpAndSettle();
      final top = _top(tester);
      for (final view in const [
        RawScheduleView.month(),
        RawScheduleView.day(),
      ]) {
        await tester.pumpWidget(
          harness(_schedule(controller: controller, view: view)),
        );
        await tester.pump();
      }
      expect(_top(tester), closeTo(top, 0.01));
    });
  });

  group('a year', () {
    const year = RawScheduleView.year();
    double of(WidgetTester tester, String month) =>
        tester.getTopLeft(find.text(month)).dy;

    testWidgets('has twelve months with their events, three in a row', (
      tester,
    ) async {
      final loaded = <RawDateRange>[], shown = <DateTime>[];
      final controller = _keep(RawScheduleController());
      await _pump(
        tester,
        _schedule(
          controller: controller,
          view: year,
          events: [
            ..._week,
            Booking('Over two months', _at(30, 9), DateTime(2027, 2, 2, 12)),
            Booking(
              'Last year',
              DateTime(2026, 12, 31),
              DateTime(2026, 12, 31, 9),
            ),
          ],
          onDaysChanged: loaded.add,
          onMonthPressed: shown.add,
        ),
      );
      expect(find.text('2027'), findsOne);
      expect(find.text('${_week.length + 1} events'), findsOne);
      expect(find.text('1 event'), findsOne);
      expect(of(tester, 'March'), of(tester, 'January'));
      expect(of(tester, 'April'), greaterThan(of(tester, 'January')));
      expect(loaded, [RawDateRange(DateTime(2027), DateTime(2027, 12, 31))]);
      // The month of today opens on today, another one on its first day.
      await tester.tap(find.text('March'));
      await tester.tap(find.text('January'));
      expect(shown, [DateTime(2027, 3), _at(5)]);
      await tester.tap(find.text('on '));
      await tester.pump();
      expect(find.text('2028'), findsOne);
      expect(controller.date, DateTime(2028, 1, 5));
      expect(loaded.last, RawDateRange(DateTime(2028), DateTime(2028, 12, 31)));
    });

    testWidgets('the arrow keys go by months, and on into the next year', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      final shown = <DateTime>[];
      await _pump(
        tester,
        _schedule(
          controller: controller,
          view: year,
          onMonthPressed: shown.add,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      Future<void> goes(LogicalKeyboardKey key, DateTime month) async {
        await _press(tester, key);
        await tester.pump();
        expect(
          (controller.date.year, controller.date.month),
          (month.year, month.month),
          reason: '$key',
        );
        final holder = FocusManager.instance.primaryFocus!.context!;
        expect(
          find.descendant(
            of: find.byElementPredicate((e) => e == holder),
            matching: find.text(
              RawWidgetsLocalizations.of(holder).formatMonth(month),
            ),
          ),
          findsOne,
          reason: '$key',
        );
      }

      await goes(LogicalKeyboardKey.arrowRight, DateTime(2027, 2));
      await goes(LogicalKeyboardKey.arrowDown, DateTime(2027, 5));
      await goes(LogicalKeyboardKey.home, DateTime(2027, 4));
      await goes(LogicalKeyboardKey.end, DateTime(2027, 6));
      await goes(LogicalKeyboardKey.pageUp, DateTime(2026, 6));
      await goes(LogicalKeyboardKey.pageDown, DateTime(2027, 6));
      await goes(LogicalKeyboardKey.arrowUp, DateTime(2027, 3));
      await goes(LogicalKeyboardKey.arrowUp, DateTime(2026, 12));
      await _press(tester, LogicalKeyboardKey.enter);
      expect(shown, [DateTime(2026, 12)]);
    });

    testWidgets('a screen reader hears each month with its events', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _schedule(view: year, events: [_week.first], onMonthPressed: _nothing),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('January 2027, 1 event')),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('February 2027, No events'), findsOne);
      semantics.dispose();
    });

    testWidgets('has two or one beside each other where there is no room', (
      tester,
    ) async {
      Future<(bool, bool)> beside(Size size, double scale) async {
        await _pump(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
            ),
            child: _schedule(
              key: ValueKey((size, scale)),
              view: year,
              hasHeader: false,
            ),
          ),
          size: size,
        );
        final at = of(tester, 'January');
        return (of(tester, 'February') == at, of(tester, 'March') == at);
      }

      expect(await beside(const Size(390, 760), 1), (true, true));
      expect(await beside(const Size(390, 760), 2), (true, false));
      expect(await beside(const Size(170, 760), 2), (false, false));
      // It is scrolled where it doesn't fit.
      await tester.scrollUntilVisible(
        find.text('December'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a swipe turns to the next year', (tester) async {
      final controller = _keep(RawScheduleController());
      await _pump(tester, _schedule(controller: controller, view: year));
      await tester.fling(find.text('May'), const Offset(-500, 0), 2000);
      await tester.pumpAndSettle();
      expect(find.text('2028'), findsOne);
    });
  });

  group('a month', () {
    testWidgets('has lines over days, and opens a day', (tester) async {
      final days = <DateTime>[];
      await _pump(
        tester,
        _schedule(
          view: const RawScheduleView.month(),
          onEventPressed: _nothing,
          onDayPressed: days.add,
        ),
      );
      await tester.tap(find.textContaining('more'));
      expect(days, [_at(5)]);
      await tester.tap(find.text('13'));
      expect(days.last, _at(13));
    });

    testWidgets('the arrows go by days, Tab through the events of one', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController());
      final days = <DateTime>[];
      await _pump(
        tester,
        _schedule(
          controller: controller,
          view: const RawScheduleView.month(),
          onEventPressed: _nothing,
          onDayPressed: days.add,
          hasHeader: false,
        ),
      );
      await _press(tester, _tab);
      expect(_focused(), 'Tuesday, January 5, 2027, 5 events');
      await _press(tester, _tab);
      expect(_focused(), 'Fair, Jan 5 to Jan 7');
      await _press(tester, _right);
      expect(_focused(), 'Wednesday, January 6, 2027, 2 events');
      await _press(tester, _down);
      expect(_focused(), 'Wednesday, January 13, 2027, No events');
      await _press(tester, LogicalKeyboardKey.home);
      expect(_focused(), startsWith('Sunday, January 10'));
      await _press(tester, _down, 4);
      expect(controller.date, DateTime(2027, 2, 7));
      expect(_focused(), startsWith('Sunday, February 7'));
      await _press(tester, LogicalKeyboardKey.enter);
      expect(days.last, DateTime(2027, 2, 7));
    });

    testWidgets('on a phone it has marks, and lists the chosen day', (
      tester,
    ) async {
      final pressed = <Booking>[];
      await _pump(
        tester,
        _schedule(
          view: const RawScheduleView.month(),
          onEventPressed: pressed.add,
          hasHeader: false,
        ),
        size: const Size(390, 700),
      );
      expect(_event('Workshop'), findsOne);
      expect(_event('Lunch'), findsNothing);
      await tester.tap(find.text('8'));
      await tester.pump();
      expect(_event('Workshop'), findsNothing);
      await tester.tap(_event('Lunch'));
      expect(pressed.single.title, 'Lunch');
      await _press(tester, _tab, 2);
      expect(_focused(), startsWith('Holiday'));
      await _press(tester, _down);
      expect(_focused(), startsWith('Lunch'));
      await _press(tester, _up, 2);
      expect(_focused(), startsWith('Friday, January 8'));
    });
  });

  testWidgets('a month without room for its list scrolls with it', (
    tester,
  ) async {
    await _pump(
      tester,
      _schedule(
        view: const RawScheduleView.month(),
        onEventPressed: _nothing,
        hasHeader: false,
      ),
      size: const Size(390, 300),
    );
    expect(tester.takeException(), isNull);
    expect(_event('Workshop').hitTestable(), findsNothing);
    await tester.drag(find.text('12'), const Offset(0, -300));
    await tester.pump();
    expect(_event('Workshop').hitTestable(), findsOne);
  });

  group('the list', () {
    final far = [
      for (var i = 0; i < 300; i++)
        Booking('Item $i', _at(5 + i * 2, 9), _at(5 + i * 2, 10)),
    ];

    testWidgets('goes both ways from the day, and says where it is', (
      tester,
    ) async {
      final controller = _keep(RawScheduleController(date: _at(205)));
      await _pump(
        tester,
        _schedule(
          controller: controller,
          view: const RawScheduleView.agenda(),
          events: far,
          onEventPressed: _nothing,
        ),
        size: const Size(390, 700),
      );
      expect(find.textContaining('Item 100 '), findsOne);
      expect(find.byType(RawButton).evaluate().length, lessThan(60));
      await tester.drag(
        find.byType(RawSchedule<Booking>),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(controller.date.isBefore(_at(205)), isTrue);
      expect(find.textContaining('Item 99 '), findsOne);
    });

    testWidgets('a day stands beside its events, and a month over its days', (
      tester,
    ) async {
      await _pump(
        tester,
        RawSchedule<Booking>(
          controller: _keep(RawScheduleController(date: _at(5))),
          view: const RawScheduleView.agenda(),
          events: [
            Booking('Lunch', _at(5, 12), _at(5, 13)),
            Booking('Dinner', _at(5, 19), _at(5, 21)),
            Booking('Trip', _at(40, 9), _at(40, 10)),
          ],
          slotOf: _slotOf,
          labelOf: (b) => b.title,
          now: () => _at(6, 9),
          sizes: const RawScheduleSizes(listHead: 60),
          listHeadBuilder: (context, day) => Text(
            '${day.label} ${day.numberLabel}${day.eventCount == 0 ? ' free' : ''}',
          ),
          listMonthBuilder: (context, month) =>
              SizedBox(height: 30, child: Text('In ${month.label}')),
          eventBuilder: (context, event) =>
              SizedBox(height: 40, child: Text(event.label)),
        ),
        size: const Size(390, 700),
      );
      final head = tester.getRect(find.text('Tue 5'));
      expect(head.top, tester.getRect(_event('Lunch')).top);
      expect(tester.getRect(_event('Lunch')).left, 60);
      expect(tester.getRect(_event('Dinner')).left, 60);
      // Today has no event, and the whole width to say so.
      final today = find.ancestor(
        of: find.text('Wed 6 free'),
        matching: find.byType(ExcludeSemantics),
      );
      expect(tester.getSize(today.first).width, 390);
      expect(
        tester.getRect(find.text('In February')).top,
        lessThan(tester.getRect(find.text('Tue 9')).top),
      );
      expect(find.text('In January'), findsOne);
    });

    testWidgets('the arrows go to rows that are not built yet', (tester) async {
      await _pump(
        tester,
        _schedule(
          view: const RawScheduleView.agenda(),
          events: far,
          onEventPressed: _nothing,
          hasHeader: false,
        ),
        size: const Size(390, 300),
      );
      await _press(tester, _tab);
      expect(_focused(), startsWith('Item 0'));
      await _press(tester, _down, 40);
      expect(_focused(), startsWith('Item 40'));
      await _press(tester, _up, 40);
      expect(_focused(), startsWith('Item 0'));
    });
  });

  group('people', () {
    const people = RawScheduleView.resources([
      RawScheduleResource('ines', label: 'Inês Duarte'),
      RawScheduleResource('joao', label: 'João'),
      RawScheduleResource('ana', label: 'Ana'),
      RawScheduleResource('max', label: 'Max'),
    ]);

    testWidgets('stand beside each other with their events', (tester) async {
      await _pump(tester, _schedule(view: people));
      expect(
        tester.getRect(_event('Workshop')).left,
        lessThan(tester.getRect(_event('Review')).left),
      );
      expect(
        tester.getRect(find.text('João')).left,
        greaterThan(tester.getRect(find.text('Inês Duarte')).left),
      );
      // What is nobody's is everybody's.
      expect(_event('Fair'), findsNWidgets(4));
    });

    testWidgets('scroll sideways on a phone with their heads', (tester) async {
      final controller = _keep(RawScheduleController());
      await _pump(
        tester,
        _schedule(
          view: people,
          controller: controller,
          hasHeader: false,
          onEventPressed: _nothing,
          onCreate: _nothing,
        ),
        size: const Size(390, 700),
      );
      final head = tester.getRect(find.text('João')).left;
      final event = tester.getRect(_event('Review')).left;
      await tester.drag(
        find.byType(RawSchedule<Booking>),
        const Offset(-60, 0),
      );
      await tester.pumpAndSettle();
      expect(controller.date, _at(5));
      expect(head - tester.getRect(find.text('João')).left, greaterThan(20));
      expect(
        head - tester.getRect(find.text('João')).left,
        event - tester.getRect(_event('Review')).left,
      );
    });
  });

  group('a screen reader', () {
    testWidgets('reads a day as a heading, then its events by time', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _schedule(
          onEventPressed: _nothing,
          onCreate: _nothing,
          hasHeader: false,
        ),
      );
      final labels = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          _plain(node.label),
      ];
      final day = labels.indexOf('Tuesday, January 5, 2027, 5 events');
      expect(labels.sublist(day, day + 8), [
        'Tuesday, January 5, 2027, 5 events',
        'Free, 12:00 AM to 9:00 AM',
        'Workshop, 9:00 AM to 11:30 AM',
        'Call, 9:30 AM to 10:30 AM',
        'Interview, 10:00 AM to 11:00 AM',
        'Review, 11:00 AM to 12:30 PM',
        'Free, 12:30 PM to 5:30 PM',
        'Free, 5:30 PM to 12:00 AM',
      ]);
      expect(labels[day + 8], startsWith('Wednesday'));
      semantics.dispose();
    });

    testWidgets('in a month reads each day with its events', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _schedule(
          view: const RawScheduleView.month(),
          onEventPressed: _nothing,
          hasHeader: false,
        ),
      );
      final labels = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          _plain(node.label),
      ];
      final day = labels.indexOf('Thursday, January 7, 2027, 3 events');
      expect(labels[day + 1], startsWith('Reminder'));
      expect(labels[day + 2], startsWith('Friday'));
      semantics.dispose();
    });
  });

  group('the events of a server', () {
    testWidgets('that failed are asked for again', (tester) async {
      final asked = <RawDateRange>[];
      var answer = Completer<void>();
      Future<void> load(RawDateRange days) {
        asked.add(days);
        return (answer = Completer<void>()).future;
      }

      await _pump(tester, _schedule(onDaysChanged: load));
      await tester.pump();
      expect(find.text(' loading'), findsOne);
      answer.completeError('offline');
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text(' loading'), findsNothing);
      expect(find.text(' offline'), findsOne);

      await tester.tap(find.text('again '));
      await tester.pump();
      expect(asked, [asked.first, asked.first]);
      expect(find.text(' loading'), findsOne);
      expect(find.text(' offline'), findsNothing);
      answer.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text(' loading'), findsNothing);
      expect(find.text('again '), findsNothing);
    });

    testWidgets('of days that are out of sight say nothing', (tester) async {
      final answers = <Completer<void>>[];
      await _pump(
        tester,
        _schedule(
          onDaysChanged: (_) {
            answers.add(Completer());
            return answers.last.future;
          },
        ),
      );
      await tester.pump();
      await tester.tap(find.text('on '));
      await tester.pumpAndSettle();
      expect(answers, hasLength(2));
      answers.last.complete();
      answers.first.completeError('offline');
      await tester.pump();
      await tester.pump();
      expect(find.text(' offline'), findsNothing);
      expect(find.text(' loading'), findsNothing);
    });

    testWidgets('a fault in the code is reported, and all of them without a '
        'header', (tester) async {
      final fault = StateError('no account');
      await _pump(tester, _schedule(onDaysChanged: (_) => Future.error(fault)));
      await tester.pump();
      expect(tester.takeException(), fault);

      await _pump(
        tester,
        _schedule(
          key: UniqueKey(),
          onDaysChanged: (_) => Future.error('offline'),
          hasHeader: false,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), 'offline');
    });
  });

  testWidgets('the selected event is told to its builder and to a screen '
      'reader, and a press calls the app each time', (tester) async {
    final semantics = tester.ensureSemantics();
    final pressed = <String>[];
    for (final view in const [
      RawScheduleView.week(),
      RawScheduleView.month(),
      RawScheduleView.agenda(),
    ]) {
      for (final canPress in [true, false]) {
        await _pump(
          tester,
          _schedule(
            view: view,
            selected: _week.first,
            onEventPressed: canPress ? (b) => pressed.add(b.title) : null,
          ),
        );
        final said = [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            if (node.flagsCollection.isSelected == Tristate.isTrue)
              _plain(node.label),
        ];
        expect(said, ['Workshop, 9:00 AM to 11:30 AM'], reason: '${view.kind}');
      }
      await _pump(
        tester,
        _schedule(
          view: view,
          selected: _week.first,
          onEventPressed: (b) => pressed.add(b.title),
        ),
      );
      pressed.clear();
      await tester.tap(_event('Workshop').first);
      await tester.tap(_event('Workshop').first);
      expect(pressed, ['Workshop', 'Workshop'], reason: '${view.kind}');
    }
    semantics.dispose();
  });

  testWidgets('the clocks change: an hour is left out of the background', (
    tester,
  ) async {
    final backgrounds = <RawScheduleBackgroundDetails>[];
    await _pump(
      tester,
      RawSchedule<Booking>(
        controller: _keep(RawScheduleController(date: DateTime(2027, 3, 28))),
        view: const RawScheduleView.days(2),
        events: [
          Booking(
            'Early',
            DateTime.utc(2027, 3, 28, 0, 30),
            DateTime.utc(2027, 3, 28, 1, 30),
          ),
        ],
        slotOf: _slotOf,
        labelOf: (b) => b.title,
        zone: RawScheduleZone(
          'Berlin',
          offsetAt: (utc) => Duration(
            hours: utc.isBefore(DateTime.utc(2027, 3, 28, 1)) ? 1 : 2,
          ),
        ),
        now: () => DateTime(2027),
        eventBuilder: (context, event) => SizedBox.expand(
          key: ValueKey(event.label),
          child: Text(event.timeLabel),
        ),
        backgroundBuilder: (context, background) {
          backgrounds.add(background);
          return const SizedBox.expand();
        },
      ),
    );
    expect(backgrounds.first.leftOut, (top: 2 * 48.0, bottom: 3 * 48.0));
    expect(backgrounds.last.leftOut, isNull);
    expect(_textWith('1:30 AM – 3:30 AM'), findsOne);
    expect(tester.getSize(find.byKey(const ValueKey('Early'))).height, 2 * 48);
  });

  testWidgets('nothing overflows at twice the text on a phone', (tester) async {
    for (final view in const [
      RawScheduleView.days(3),
      RawScheduleView.week(),
      RawScheduleView.month(),
      RawScheduleView.agenda(),
    ]) {
      await _pump(
        tester,
        _schedule(
          view: view,
          onEventPressed: _nothing,
          onCreate: _nothing,
          hasHeader: false,
        ),
        size: const Size(390, 700),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    }
  });
}

RawScheduleController _keep(RawScheduleController controller) {
  addTearDown(controller.dispose);
  return controller;
}

class RawScheduleClocked extends StatelessWidget {
  const RawScheduleClocked(this.now, {super.key});
  final ValueGetter<DateTime> now;
  @override
  Widget build(BuildContext context) => RawSchedule<Booking>(
    events: const [],
    slotOf: _slotOf,
    labelOf: (b) => b.title,
    now: now,
    eventBuilder: (context, event) => Text(event.label),
    nowBuilder: (context) =>
        const SizedBox(height: 2, child: ColoredBox(color: Color(0xFFDD0000))),
  );
}
