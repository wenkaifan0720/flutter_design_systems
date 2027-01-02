// Events of a schedule that are moved, made longer and drawn: with a mouse, a
// finger and the keyboard.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/schedule_clock.dart';
import 'package:ui_core/src/internal/schedule_moves.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// The app makes a new one for each change.
class _Meeting {
  const _Meeting(this.name, this.slot);

  final String name;
  final RawScheduleSlot slot;
}

DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime(2027, 1, day, hour, minute);

RawScheduleSlot _slot(DateTime from, DateTime to, [Object? person]) =>
    RawScheduleSlot(from, to, resource: person);

// The week of 3 to 9 January 2027, which begins on a Sunday.
final _week = [
  _Meeting('Review', _slot(_at(5, 9), _at(5, 10), 'ines')),
  _Meeting('Odd', _slot(_at(6, 9, 7), _at(6, 10, 7), 'ines')),
  _Meeting('Short', _slot(_at(7, 9), _at(7, 9, 15), 'joao')),
  _Meeting('Night', _slot(_at(4, 22), _at(5, 6))),
  _Meeting('Fair', RawScheduleSlot.allDay(_at(5), _at(6))),
];

const _hour = 48.0;

class _Page extends StatefulWidget {
  const _Page({
    this.view = const RawScheduleView.week(),
    this.events,
    this.canMove,
    this.moves = true,
    this.zone,
    this.target = 0,
  });

  final RawScheduleView view;
  final List<_Meeting>? events;
  final bool Function(_Meeting event, RawScheduleSlot slot)? canMove;
  final bool moves;
  final RawScheduleZone? zone;
  final double target;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late List<_Meeting> events = widget.events ?? _week;
  final moved = <(String, RawScheduleSlot)>[];
  final made = <RawScheduleSlot>[];
  final pressed = <String>[];

  RawScheduleSlot of(String name) =>
      events.firstWhere((event) => event.name == name).slot;

  @override
  Widget build(BuildContext context) => RawSchedule<_Meeting>(
    view: widget.view,
    events: events,
    slotOf: (event) => event.slot,
    labelOf: (event) => event.name,
    onEventPressed: (event) => pressed.add(event.name),
    onCreate: made.add,
    onMove: !widget.moves
        ? null
        : (event, slot) => setState(() {
            moved.add((event.name, slot));
            events = [
              for (final it in events)
                it == event ? _Meeting(it.name, slot) : it,
            ];
          }),
    canMove: widget.canMove,
    zone: widget.zone,
    now: () => _at(5, 10, 20),
    sizes: RawScheduleSizes(target: widget.target),
    workingHours: (day, person) => const RawScheduleHours(
      RawTimeOfDay(hour: 8, minute: 0),
      RawTimeOfDay(hour: 17, minute: 0),
    ),
    freeBuilder: (context, free) => free.isDrawn
        ? Text('New ${free.timeLabel}', key: const ValueKey('new'))
        : const SizedBox.expand(),
    eventBuilder: (context, event) => SizedBox.expand(
      key: ValueKey(
        '${event.data.name}${event.startsBefore ? ' later' : ''}'
        '${event.isPreview ? ' goes' : ''}',
      ),
      child: Text(
        [
          event.label,
          event.timeLabel,
          if (event.states.contains(WidgetState.dragged)) 'away',
          if (event.states.contains(WidgetState.focused)) 'focused',
          if (event.states.contains(WidgetState.hovered)) 'hovered',
          for (final edge in event.handles) edge.name,
        ].join(' '),
        maxLines: 1,
      ),
    ),
  );
}

Future<_PageState> _open(
  WidgetTester tester,
  _Page page, {
  Size size = const Size(1100, 700),
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    harness(page, textDirection: direction, textScale: scale),
  );
  await tester.pump();
  return tester.state<_PageState>(find.byType(_Page));
}

Finder _event(String name) => find.byKey(ValueKey(name));
Finder _goes(String name) => find.byKey(ValueKey('$name goes'));

String _text(WidgetTester tester, Finder event) => tester
    .widget<Text>(find.descendant(of: event, matching: find.byType(Text)))
    .data!
    .replaceAll(String.fromCharCode(0x202F), ' ');

// How wide a day of the week is.
double _dayOf(WidgetTester tester) =>
    tester.getSize(_event('Review')).width + 8;

Future<TestGesture> _take(
  WidgetTester tester,
  Offset at, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
  bool holds = true,
}) async {
  final pointer = await tester.createGesture(kind: kind);
  if (kind == PointerDeviceKind.mouse) {
    await pointer.addPointer(location: at);
    await tester.pump();
  }
  await pointer.down(at);
  if (kind != PointerDeviceKind.mouse && holds) {
    await tester.pump(const Duration(milliseconds: 600));
  }
  await _settle(tester);
  return pointer;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _by(WidgetTester tester, TestGesture pointer, Offset by) async {
  // In steps, as a hand goes. A mouse sends several in a frame.
  for (var i = 0; i < 8; i++) {
    await pointer.moveBy(by / 8);
    if (i.isOdd) await tester.pump(const Duration(milliseconds: 16));
  }
  await _settle(tester);
}

Future<void> _drop(WidgetTester tester, TestGesture pointer) async {
  await pointer.up();
  await _settle(tester);
  await pointer.removePointer();
  await _settle(tester);
}

Future<void> _key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  int times = 1,
  bool shift = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(key);
    await _settle(tester);
  }
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

// Gives the focus to an event.
Future<void> _focus(WidgetTester tester, String name) async {
  Focus.of(
    tester.element(
      find.descendant(of: _event(name), matching: find.byType(Text)),
    ),
  ).requestFocus();
  await _settle(tester);
}

const _space = LogicalKeyboardKey.space,
    _enter = LogicalKeyboardKey.enter,
    _escape = LogicalKeyboardKey.escape,
    _up = LogicalKeyboardKey.arrowUp,
    _down = LogicalKeyboardKey.arrowDown,
    _left = LogicalKeyboardKey.arrowLeft,
    _right = LogicalKeyboardKey.arrowRight;

// Berlin: an hour ahead, and two from 28 March to 31 October 2027.
final _berlin = const ScheduleClock(_berlinAt);
Duration _berlinAt(DateTime utc) => Duration(
  hours:
      utc.isBefore(DateTime.utc(2027, 3, 28, 1)) ||
          !utc.isBefore(DateTime.utc(2027, 10, 31, 1))
      ? 1
      : 2,
);

void main() {
  group('where it goes', () {
    final moves = ScheduleMoves(_berlin, 15, isUtc: true);
    RawScheduleSlot slot(DateTime from, int minutes) =>
        RawScheduleSlot(from, from.add(Duration(minutes: minutes)));

    test('to the nearest step, or where it is', () {
      final own = DateTime.utc(2027, 1, 5, 9, 7);
      DateTime at(int minute) => DateTime.utc(2027, 1, 5, 9, minute);
      expect(moves.nearest(at(8), own), own);
      expect(moves.nearest(at(13), own), at(15));
      expect(moves.nearest(at(2), own), at(0));
      expect(moves.nearest(at(38), own), at(45));
    });

    test('it lasts as long over the nights on which the clock is changed', () {
      for (final (night, hours) in [
        (DateTime.utc(2027, 3, 26, 21), 23),
        (DateTime.utc(2027, 10, 29, 20), 25),
      ]) {
        // Two nights before, from ten to six.
        final before = slot(night, 8 * 60);
        final wall = _berlin.wallOf(before.start);
        expect(wall.hour, 22);
        final after = moves.daysLater(before, 1, resource: null);
        expect(_berlin.wallOf(after.start).hour, 22);
        expect(after.duration, before.duration);
        expect(
          moves
              .daysLater(before, 2, resource: null)
              .start
              .difference(after.start)
              .inHours,
          hours,
        );
      }
    });

    test('an hour that is left out is passed over', () {
      // Half past one, before the clock goes from two to three.
      final before = slot(DateTime.utc(2027, 3, 28, 0, 30), 30);
      expect(_berlin.wallOf(before.start).hour, 1);
      var it = moves.stepped(before, forward: true);
      expect(_berlin.wallOf(it.start), DateTime.utc(2027, 3, 28, 1, 45));
      it = moves.stepped(it, forward: true);
      expect(_berlin.wallOf(it.start), DateTime.utc(2027, 3, 28, 3));
      it = moves.stepped(it, forward: false);
      expect(_berlin.wallOf(it.start), DateTime.utc(2027, 3, 28, 1, 45));
      expect(
        moves
            .startingAt(
              before,
              DateTime.utc(2027, 3, 28, 2, 30),
              resource: null,
            )
            .start,
        DateTime.utc(2027, 3, 28, 1),
      );
    });

    test('it is a step long at least, or as long as it was', () {
      final hour = slot(DateTime.utc(2027, 1, 5, 9), 60);
      final short = slot(DateTime.utc(2027, 1, 5, 9), 5);
      final early = DateTime.utc(2027, 1, 5, 8);
      int after(RawScheduleSlot it, {required bool isEnd}) => moves
          .stretchedTo(
            it,
            isEnd ? early : early.add(const Duration(hours: 6)),
            isEnd: isEnd,
          )
          .duration
          .inMinutes;
      expect(after(hour, isEnd: true), 15);
      expect(after(hour, isEnd: false), 15);
      expect(after(short, isEnd: true), 5);
      final least = slot(DateTime.utc(2027, 1, 5, 9), 15);
      expect(moves.edgeStepped(least, isEnd: true, forward: false), isNull);
      expect(moves.edgeStepped(least, isEnd: false, forward: true), isNull);
      expect(
        moves.edgeStepped(least, isEnd: false, forward: false)!.duration,
        const Duration(minutes: 30),
      );
    });

    test('whole days are a day long at least', () {
      final fair = RawScheduleSlot.allDay(_at(5), _at(7));
      RawScheduleSlot days(int from, int to) =>
          RawScheduleSlot.allDay(_at(from), _at(to));
      expect(moves.stretchedBy(fair, 2, isEnd: true), days(5, 9));
      expect(moves.stretchedBy(fair, -9, isEnd: true), days(5, 5));
      expect(moves.stretchedBy(fair, -1, isEnd: false), days(4, 7));
      expect(moves.stretchedBy(fair, 9, isEnd: false), days(7, 7));
      expect(moves.daysLater(fair, 26, resource: null).lastDay, _at(33));
    });
  });

  group('with a mouse', () {
    testWidgets('an event goes to another day and time', (tester) async {
      final page = await _open(tester, const _Page());
      final from = tester.getRect(_event('Review'));
      final day = _dayOf(tester);
      final pointer = await _take(tester, from.center);
      expect(_goes('Review'), findsNothing);
      await _by(tester, pointer, Offset(day, 1.3 * _hour));
      // Its old place is still there, and the new one is at a step.
      expect(_text(tester, _event('Review')), contains('away'));
      expect(tester.getRect(_event('Review')), from);
      final to = tester.getRect(_goes('Review'));
      expect(to.top - from.top, 1.25 * _hour);
      expect(to.left - from.left, closeTo(day, 0.1));
      expect(_text(tester, _goes('Review')), contains('10:15 AM – 11:15 AM'));
      expect(page.moved, isEmpty);
      await _drop(tester, pointer);
      expect(page.moved, hasLength(1));
      expect(page.of('Review'), _slot(_at(6, 10, 15), _at(6, 11, 15), 'ines'));
      expect(_goes('Review'), findsNothing);
      expect(tester.getRect(_event('Review')).top, to.top);
      expect(page.pressed, isEmpty);
    });

    testWidgets('nothing under it is hovered', (tester) async {
      await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Review')));
      await _by(tester, pointer, Offset(_dayOf(tester), 0));
      expect(_text(tester, _event('Odd')), isNot(contains('hovered')));
      await _drop(tester, pointer);
      final after = await _take(tester, tester.getCenter(_event('Odd')));
      expect(_text(tester, _event('Odd')), contains('hovered'));
      await _drop(tester, after);
    });

    testWidgets('a click presses it', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Review')));
      await pointer.moveBy(const Offset(1, 2));
      await _drop(tester, pointer);
      expect(page.pressed, ['Review']);
      expect(page.moved, isEmpty);
    });

    testWidgets('let go of where it was, nothing changes', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Odd')));
      await _by(tester, pointer, const Offset(0, 40));
      await _by(tester, pointer, const Offset(0, -41));
      expect(_text(tester, _goes('Odd')), contains('9:07'));
      await _drop(tester, pointer);
      expect(page.moved, isEmpty);
      expect(page.pressed, isEmpty);
    });

    testWidgets('one that begins at 9:07 goes to a step, or keeps its minute '
        'on another day', (tester) async {
      final page = await _open(tester, const _Page());
      final day = _dayOf(tester);
      var pointer = await _take(tester, tester.getCenter(_event('Odd')));
      await _by(tester, pointer, Offset(day, 1));
      await _drop(tester, pointer);
      expect(page.of('Odd').start, _at(7, 9, 7));
      pointer = await _take(tester, tester.getCenter(_event('Odd')));
      await _by(tester, pointer, const Offset(0, 0.4 * _hour));
      await _drop(tester, pointer);
      expect(page.of('Odd').start, _at(7, 9, 30));
      expect(page.of('Odd').end, _at(7, 10, 30));
    });

    testWidgets('its edges make it longer and shorter', (tester) async {
      final page = await _open(tester, const _Page());
      var box = tester.getRect(_event('Review'));
      var pointer = await _take(tester, box.bottomCenter - const Offset(0, 2));
      await _by(tester, pointer, const Offset(300, 0.8 * _hour));
      expect(tester.getRect(_goes('Review')).height, 1.75 * _hour);
      // Beside another column it is still its own.
      expect(tester.getRect(_goes('Review')).left, box.left);
      await _drop(tester, pointer);
      expect(page.of('Review'), _slot(_at(5, 9), _at(5, 10, 45), 'ines'));
      box = tester.getRect(_event('Review'));
      pointer = await _take(tester, box.topCenter + const Offset(0, 2));
      await _by(tester, pointer, const Offset(0, 5 * _hour));
      await _drop(tester, pointer);
      expect(page.of('Review'), _slot(_at(5, 10, 30), _at(5, 10, 45), 'ines'));
      expect(page.pressed, isEmpty);
    });

    testWidgets('an event of a quarter keeps its end until that is moved', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      // It is drawn higher than it lasts.
      final box = tester.getRect(_event('Short'));
      expect(box.height, 24);
      var pointer = await _take(tester, box.bottomCenter - const Offset(0, 2));
      await _by(tester, pointer, const Offset(0, 8));
      await _by(tester, pointer, const Offset(0, -8));
      await _drop(tester, pointer);
      expect(page.moved, isEmpty);
      pointer = await _take(tester, box.bottomCenter - const Offset(0, 2));
      await _by(tester, pointer, const Offset(0, 0.5 * _hour));
      await _drop(tester, pointer);
      expect(page.of('Short').end, _at(7, 9, 45));
    });

    testWidgets('one over midnight is moved by either of its parts', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      // The morning of the 5th, which begins at the top of the day.
      await tester.drag(
        find.byType(RawSchedule<_Meeting>),
        const Offset(0, 420),
        kind: PointerDeviceKind.trackpad,
      );
      await tester.pumpAndSettle();
      final later = tester.getRect(_event('Night later'));
      final pointer = await _take(tester, later.center);
      await _by(tester, pointer, Offset(_dayOf(tester), _hour));
      await _drop(tester, pointer);
      expect(page.of('Night'), _slot(_at(5, 23), _at(6, 7)));
    });

    testWidgets('a new one is drawn, up as well as down', (tester) async {
      final page = await _open(tester, const _Page());
      final review = tester.getRect(_event('Review'));
      // One o'clock on the 5th.
      final one = review.topCenter + const Offset(0, 4 * _hour + 2);
      var pointer = await _take(tester, one);
      await _by(tester, pointer, const Offset(4, 1.1 * _hour));
      final drawn = tester.getRect(find.byKey(const ValueKey('new')));
      expect(drawn.top, review.top + 4 * _hour);
      expect(drawn.height, 1.25 * _hour);
      expect(page.made, isEmpty);
      await _drop(tester, pointer);
      expect(page.made, [_slot(_at(5, 13), _at(5, 14, 15))]);
      expect(find.byKey(const ValueKey('new')), findsNothing);

      pointer = await _take(tester, one);
      await _by(tester, pointer, const Offset(0, -0.7 * _hour));
      await _drop(tester, pointer);
      expect(page.made.last, _slot(_at(5, 12, 15), _at(5, 13, 15)));

      // A click that slips by a pixel makes one of an hour.
      pointer = await _take(tester, one);
      await pointer.moveBy(const Offset(1, 1));
      await _drop(tester, pointer);
      expect(page.made.last, _slot(_at(5, 13), _at(5, 14)));
      expect(page.made, hasLength(3));
    });

    testWidgets('Escape puts it back', (tester) async {
      final page = await _open(tester, const _Page());
      var pointer = await _take(tester, tester.getCenter(_event('Review')));
      await _by(tester, pointer, const Offset(0, 2 * _hour));
      expect(_goes('Review'), findsOne);
      await _key(tester, _escape);
      expect(_goes('Review'), findsNothing);
      expect(_text(tester, _event('Review')), isNot(contains('away')));
      await _drop(tester, pointer);
      pointer = await _take(
        tester,
        tester.getCenter(_event('Review')) + const Offset(0, 4 * _hour),
      );
      await _by(tester, pointer, const Offset(0, _hour));
      await _key(tester, _escape);
      await _drop(tester, pointer);
      expect(page.moved, isEmpty);
      expect(page.made, isEmpty);
      expect(page.pressed, isEmpty);
    });

    testWidgets('canMove forbids a place, or to take it at all', (
      tester,
    ) async {
      final page = await _open(
        tester,
        _Page(
          canMove: (event, slot) =>
              event.name != 'Odd' && slot.start.hour != 11,
        ),
      );
      var pointer = await _take(tester, tester.getCenter(_event('Review')));
      await _by(tester, pointer, const Offset(0, 2 * _hour));
      // Over a closed hour it is where it would go back to.
      expect(tester.getRect(_goes('Review')), tester.getRect(_event('Review')));
      await _drop(tester, pointer);
      expect(page.moved, isEmpty);
      pointer = await _take(tester, tester.getCenter(_event('Odd')));
      await _by(tester, pointer, const Offset(0, 3 * _hour));
      expect(_goes('Odd'), findsNothing);
      await _drop(tester, pointer);
      await tester.tap(_event('Odd'), kind: PointerDeviceKind.mouse);
      expect(page.moved, isEmpty);
      expect(page.pressed, ['Odd']);
    });

    testWidgets('at the side it turns to the next week', (tester) async {
      final page = await _open(tester, _Page(events: [_week.first]));
      final day = _dayOf(tester);
      var pointer = await _take(tester, tester.getCenter(_event('Review')));
      final y = tester.getCenter(_event('Review')).dy;
      await pointer.moveTo(Offset(900, y));
      await _settle(tester);
      await pointer.moveTo(Offset(1095, y));
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      expect(_event('Review'), findsNothing);
      expect(_goes('Review'), findsOne);
      await pointer.moveTo(Offset(1095 - 1.5 * day, y + _hour));
      await _settle(tester);
      await _drop(tester, pointer);
      expect(page.of('Review').start, _at(15, 10));
      expect(_event('Review'), findsOne);

      // Put back, it is in the week it came from.
      pointer = await _take(tester, tester.getCenter(_event('Review')));
      await pointer.moveTo(Offset(900, y));
      await _settle(tester);
      await pointer.moveTo(Offset(1095, y));
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      expect(_event('Review'), findsNothing);
      await _key(tester, _escape);
      await _drop(tester, pointer);
      expect(_event('Review'), findsOne);
      expect(page.moved, hasLength(1));
    });

    testWidgets('it scrolls the hours near their edge', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Review')));
      await pointer.moveTo(Offset(tester.getCenter(_event('Review')).dx, 690));
      for (var i = 0; i < 240; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await _drop(tester, pointer);
      expect(page.of('Review').start.hour, greaterThan(21));
      expect(page.of('Review').start.day, 5);
    });
  });

  group('whole days', () {
    testWidgets('are moved along the line, and their edges', (tester) async {
      final page = await _open(tester, const _Page());
      final day = _dayOf(tester);
      // Taken on its second day.
      var box = tester.getRect(_event('Fair'));
      expect(box.width, closeTo(2 * day, 0.1));
      var pointer = await _take(tester, box.centerRight - Offset(day / 2, 0));
      await _by(tester, pointer, Offset(day, 0));
      expect(tester.getRect(_goes('Fair')).left - box.left, closeTo(day, 0.1));
      await _drop(tester, pointer);
      expect(page.of('Fair'), RawScheduleSlot.allDay(_at(6), _at(7)));
      box = tester.getRect(_event('Fair'));
      pointer = await _take(tester, box.centerRight - const Offset(2, 0));
      await _by(tester, pointer, Offset(day, 0));
      await _drop(tester, pointer);
      expect(page.of('Fair'), RawScheduleSlot.allDay(_at(6), _at(8)));
      box = tester.getRect(_event('Fair'));
      pointer = await _take(tester, box.centerLeft + const Offset(2, 0));
      await _by(tester, pointer, Offset(-2 * day, 0));
      await _drop(tester, pointer);
      expect(page.of('Fair'), RawScheduleSlot.allDay(_at(4), _at(8)));
    });

    testWidgets('in a month an event keeps its time', (tester) async {
      final page = await _open(
        tester,
        const _Page(view: RawScheduleView.month()),
      );
      const day = 1100 / 7;
      final box = tester.getRect(_event('Review'));
      final pointer = await _take(tester, box.center);
      await _by(tester, pointer, const Offset(2 * day, 120));
      expect(tester.getRect(_goes('Review')).left - box.left, closeTo(314, 1));
      await _drop(tester, pointer);
      expect(page.of('Review'), _slot(_at(14, 9), _at(14, 10), 'ines'));
    });
  });

  testWidgets('a person gives an event to another', (tester) async {
    final page = await _open(
      tester,
      const _Page(
        view: RawScheduleView.resources([
          RawScheduleResource('ines', label: 'Inês'),
          RawScheduleResource('joao', label: 'João'),
        ]),
      ),
    );
    final box = tester.getRect(_event('Review'));
    final pointer = await _take(tester, box.center);
    await _by(tester, pointer, Offset(box.width, _hour));
    await _drop(tester, pointer);
    expect(page.of('Review'), _slot(_at(5, 10), _at(5, 11), 'joao'));
    // With the keyboard, and no further than the last person.
    await _focus(tester, 'Review');
    await _key(tester, _space);
    await _key(tester, _right);
    await _key(tester, _left, times: 3);
    await _key(tester, _enter);
    expect(page.of('Review'), _slot(_at(5, 10), _at(5, 11), 'ines'));
  });

  group('with a finger', () {
    const touch = PointerDeviceKind.touch;

    testWidgets('held, an event is moved, and has handles then', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      var pointer = await _take(
        tester,
        tester.getCenter(_event('Review')),
        kind: touch,
      );
      expect(_text(tester, _goes('Review')), contains('start end'));
      await _by(tester, pointer, const Offset(0, 2 * _hour));
      await _drop(tester, pointer);
      expect(page.of('Review').start, _at(5, 11));
      expect(_text(tester, _event('Review')), contains('start end'));

      // A handle needs no holding, and reaches past the event.
      final box = tester.getRect(_event('Review'));
      pointer = await _take(
        tester,
        box.bottomCenter + const Offset(0, 10),
        kind: touch,
        holds: false,
      );
      await _by(tester, pointer, const Offset(0, _hour));
      await _drop(tester, pointer);
      expect(page.of('Review'), _slot(_at(5, 11), _at(5, 13), 'ines'));

      // Gone as something else is touched.
      await tester.tapAt(box.bottomCenter + const Offset(0, 3 * _hour));
      await _settle(tester);
      expect(_text(tester, _event('Review')), isNot(contains('end')));
      expect(page.made, isEmpty);
    });

    testWidgets('let go of where it was, the hours stay too', (tester) async {
      final page = await _open(
        tester,
        _Page(events: [_Meeting('Late', _slot(_at(5, 18), _at(5, 19)))]),
      );
      // So that the place for the focus is out of sight.
      final hours = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(RawSchedule<_Meeting>),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      hours.position.jumpTo(hours.position.maxScrollExtent);
      await _settle(tester);
      final box = tester.getRect(_event('Late'));
      await tester.longPressAt(box.center);
      await _settle(tester);
      expect(tester.getRect(_event('Late')), box);
      expect(_text(tester, _event('Late')), contains('start end'));
      expect(page.moved, isEmpty);
    });

    testWidgets('without holding it scrolls, also from an edge', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      final box = tester.getRect(_event('Review'));
      for (final at in [box.center, box.bottomCenter - const Offset(0, 2)]) {
        final top = tester.getRect(_event('Review')).top;
        final pointer = await _take(tester, at, kind: touch, holds: false);
        await _by(tester, pointer, const Offset(0, 60));
        await _drop(tester, pointer);
        await tester.pumpAndSettle();
        expect(tester.getRect(_event('Review')).top, greaterThan(top + 20));
        await tester.drag(
          find.byType(RawSchedule<_Meeting>),
          Offset(0, top - tester.getRect(_event('Review')).top),
          touchSlopY: 0,
        );
        await tester.pumpAndSettle();
      }
      expect(page.moved, isEmpty);
      expect(page.made, isEmpty);
    });

    testWidgets('held on free time it makes an hour, or more', (tester) async {
      final page = await _open(tester, const _Page());
      final one =
          tester.getRect(_event('Review')).topCenter +
          const Offset(0, 4 * _hour + 6);
      var pointer = await _take(tester, one, kind: touch);
      expect(tester.getSize(find.byKey(const ValueKey('new'))).height, _hour);
      expect(page.made, isEmpty);
      await _drop(tester, pointer);
      expect(page.made, [_slot(_at(5, 13), _at(5, 14))]);
      pointer = await _take(tester, one, kind: touch);
      await _by(tester, pointer, const Offset(0, 1.5 * _hour));
      await _drop(tester, pointer);
      expect(page.made.last, _slot(_at(5, 13), _at(5, 14, 45)));
      // A tap makes nothing.
      await tester.tapAt(one);
      await _settle(tester);
      expect(page.made, hasLength(2));
    });

    testWidgets('a short event is pressed a little beside it', (tester) async {
      final page = await _open(tester, const _Page(target: 40));
      final box = tester.getRect(_event('Short'));
      await tester.tapAt(box.topCenter - const Offset(0, 7));
      await tester.tapAt(box.bottomCenter + const Offset(0, 7));
      expect(page.pressed, ['Short', 'Short']);
      await tester.tapAt(box.bottomCenter + const Offset(0, 14));
      expect(page.pressed, hasLength(2));
    });

    testWidgets('but not where the next one begins', (tester) async {
      final page = await _open(
        tester,
        _Page(
          target: 40,
          events: [
            _Meeting('Review', _slot(_at(5, 9), _at(5, 9, 30))),
            _Meeting('Next', _slot(_at(5, 9, 30), _at(5, 10))),
          ],
        ),
      );
      final box = tester.getRect(_event('Review'));
      await tester.tapAt(box.bottomCenter - const Offset(0, 2));
      await tester.tapAt(box.bottomCenter + const Offset(0, 2));
      expect(page.pressed, ['Review', 'Next']);
    });
  });

  group('with the keyboard', () {
    testWidgets('Space takes, arrows move, Shift changes the end', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Review');
      await _key(tester, _space);
      await _key(tester, _down, times: 3);
      await _key(tester, _right);
      await _key(tester, _down, shift: true);
      expect(_text(tester, _goes('Review')), contains('9:45 AM – 11:00 AM'));
      expect(page.moved, isEmpty);
      await _key(tester, _enter);
      expect(page.of('Review'), _slot(_at(6, 9, 45), _at(6, 11), 'ines'));
      expect(page.moved, hasLength(1));
      // It keeps the focus, and can be taken again.
      expect(_text(tester, _event('Review')), contains('focused'));
      await _key(tester, _space);
      await _key(tester, _left);
      await _key(tester, _escape);
      expect(page.moved, hasLength(1));
      expect(_text(tester, _event('Review')), contains('focused'));
      await _key(tester, _enter);
      expect(page.pressed, ['Review']);
    });

    testWidgets('it goes on into the next week, and back with Escape', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Review');
      await _key(tester, _space);
      await _key(tester, _right, times: 7);
      expect(_goes('Review'), findsOne);
      expect(_event('Review'), findsNothing);
      await _key(tester, _enter);
      expect(page.of('Review').start, _at(12, 9));
      expect(_text(tester, _event('Review')), contains('focused'));
      await _key(tester, _space);
      await _key(tester, _left, times: 7);
      expect(_event('Review'), findsNothing);
      await _key(tester, _escape);
      expect(page.moved, hasLength(1));
      expect(_text(tester, _event('Review')), contains('focused'));
    });

    testWidgets('it stays on its day, and passes over what is closed', (
      tester,
    ) async {
      final page = await _open(
        tester,
        _Page(canMove: (event, slot) => slot.start.hour != 10),
      );
      await _focus(tester, 'Review');
      await _key(tester, _space);
      await _key(tester, _down, times: 4);
      await _key(tester, _enter);
      expect(page.of('Review').start, _at(5, 11));
      await _key(tester, _space);
      await _key(tester, _up, times: 60);
      await _key(tester, _enter);
      expect(page.of('Review').start, _at(5));
    });

    testWidgets('whole days go by days, and in a month by weeks', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Fair');
      await _key(tester, _space);
      await _key(tester, _right);
      await _key(tester, _right, shift: true);
      await _key(tester, _enter);
      expect(page.of('Fair'), RawScheduleSlot.allDay(_at(6), _at(8)));
      await tester.pumpWidget(const SizedBox());
      final month = await _open(
        tester,
        const _Page(view: RawScheduleView.month()),
      );
      await _focus(tester, 'Review');
      await _key(tester, _space);
      await _key(tester, _down, times: 5);
      await _key(tester, _enter);
      expect(month.of('Review').start, _at(5 + 35, 9));
      expect(_event('Review'), findsOne);
    });

    testWidgets('from right to left the arrows go with the days', (
      tester,
    ) async {
      final page = await _open(
        tester,
        const _Page(),
        direction: TextDirection.rtl,
      );
      await _focus(tester, 'Review');
      await _key(tester, _space);
      await _key(tester, _left);
      await _key(tester, _enter);
      expect(page.of('Review').start, _at(6, 9));
      final box = tester.getRect(_event('Review'));
      final pointer = await _take(tester, box.center);
      await _by(tester, pointer, Offset(_dayOf(tester), 0));
      expect(tester.getRect(_goes('Review')).left, greaterThan(box.right));
      await _drop(tester, pointer);
      expect(page.of('Review').start, _at(5, 9));
    });
  });

  testWidgets('a screen reader takes it, and hears where it is', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {
          'type': 'announce',
          'data': {'message': final String it},
        }) {
          said.add(it.replaceAll(String.fromCharCode(0x202F), ' '));
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await _open(tester, const _Page());
    final node = tester.getSemantics(_event('Review'));
    expect(
      node.label.replaceAll(String.fromCharCode(0x202F), ' '),
      'Review, 9:00 AM to 10:00 AM',
    );
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.customSemanticsActionIds, isNotEmpty);
    await _focus(tester, 'Review');
    await _key(tester, _space);
    await _key(tester, _down);
    await tester.pump(const Duration(seconds: 2));
    expect(
      said.last,
      contains('9:15 AM to 10:15 AM, Tuesday, January 5, 2027'),
    );
    semantics.dispose();
  });

  testWidgets('in another time zone the new time is in UTC', (tester) async {
    final page = await _open(
      tester,
      _Page(
        zone: const RawScheduleZone('Berlin', offsetAt: _berlinAt),
        events: [
          _Meeting(
            'Review',
            _slot(DateTime.utc(2027, 1, 5, 8), DateTime.utc(2027, 1, 5, 9)),
          ),
        ],
      ),
    );
    final pointer = await _take(tester, tester.getCenter(_event('Review')));
    await _by(tester, pointer, const Offset(0, _hour));
    expect(_text(tester, _goes('Review')), contains('10:00 AM'));
    await _drop(tester, pointer);
    expect(page.of('Review').start, DateTime.utc(2027, 1, 5, 9));
  });

  testWidgets('at 200 % text it goes as far as the hours are high', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(), scale: 2);
    final pointer = await _take(tester, tester.getCenter(_event('Review')));
    await _by(tester, pointer, const Offset(0, 2 * _hour));
    await _drop(tester, pointer);
    expect(page.of('Review').start, _at(5, 10));
  });

  testWidgets('without onMove nothing is taken', (tester) async {
    final page = await _open(tester, const _Page(moves: false));
    final pointer = await _take(tester, tester.getCenter(_event('Review')));
    await _by(tester, pointer, const Offset(0, 2 * _hour));
    expect(_goes('Review'), findsNothing);
    await _drop(tester, pointer);
    expect(page.pressed, isEmpty);
    expect(find.byType(RawDraggable<Object>), findsNothing);
  });
}
