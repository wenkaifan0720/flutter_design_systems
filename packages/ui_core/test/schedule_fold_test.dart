import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

typedef _Event = ({String title, DateTime from, DateTime to});

DateTime _at(int day, [int hour = 0]) => DateTime(2027, 1, day, hour);

// January 2027 has six weeks from Sunday, 27 December: the 12th is in the third.
final _events = <_Event>[
  for (var i = 0; i < 24; i++)
    (title: 'Row $i.', from: _at(12, i), to: _at(12, i + 1)),
  (title: 'Lunch', from: _at(13, 12), to: _at(13, 13)),
  for (var i = 0; i < 24; i++)
    (title: 'Next $i.', from: _at(19, i), to: _at(19, i + 1)),
];

const _dayRow = 48.0, _width = 390.0;

Future<RawScheduleController> _pump(
  WidgetTester tester, {
  Size size = const Size(_width, 700),
  DateTime? date,
  TextDirection direction = TextDirection.ltr,
  double monthHead = 24,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final controller = RawScheduleController(date: date ?? _at(12));
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    harness(
      RawSchedule<_Event>(
        controller: controller,
        view: const RawScheduleView.month(),
        firstWeekday: DateTime.sunday,
        events: _events,
        slotOf: (event) => RawScheduleSlot(event.from, event.to),
        labelOf: (event) => event.title,
        onEventPressed: (_) {},
        now: () => _at(12, 10),
        sizes: RawScheduleSizes(event: 24, monthHead: monthHead),
        dayHeadBuilder: (context, day) =>
            SizedBox(height: 20, child: Text(day.label)),
        monthDayBuilder: (context, day) => ColoredBox(
          color: day.isChosen
              ? const Color(0xFF88AAEE)
              : const Color(0x00000000),
          child: SizedBox.expand(
            child: day.isInMonth ? Text(day.numberLabel!) : null,
          ),
        ),
        listHeadBuilder: (context, day) =>
            SizedBox(height: 30, child: Text('On ${day.label}')),
        eventBuilder: (context, event) =>
            event.form == RawScheduleEventForm.mark
            ? const SizedBox.shrink()
            : SizedBox(height: 40, child: Text(event.label)),
      ),
      textDirection: direction,
    ),
  );
  await tester.pump();
  return controller;
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

bool _isSeen(String text) =>
    find.text(text).hitTestable().evaluate().isNotEmpty;

// The list right under the whole month, and under one week.
const _open = 20 + 6 * _dayRow, _folded = 20 + _dayRow;

Future<void> _fold(WidgetTester tester) async {
  await tester.drag(find.text('Row 3.'), const Offset(0, -80));
  await tester.pumpAndSettle();
  expect(_y(tester, '12'), 20);
}

void main() {
  testWidgets('the month folds to the week of the day as its list scrolls', (
    tester,
  ) async {
    await _pump(tester);
    expect(_y(tester, '12'), 20 + 2 * _dayRow);
    expect(_y(tester, 'Row 0.'), _open + 30);

    // The finger holds it half way: the week is there all along.
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Row 3.')),
    );
    await finger.moveBy(const Offset(0, -kTouchSlop - 1));
    await finger.moveBy(const Offset(0, -2.5 * _dayRow));
    await tester.pump();
    expect(_y(tester, '12'), closeTo(20 + _dayRow, 0.01));
    expect(_y(tester, 'Row 0.'), closeTo(_open + 30 - 2.5 * _dayRow, 0.01));
    await finger.up();
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20);
    expect(_y(tester, 'Row 0.'), _folded + 30);
    expect(_isSeen('12'), isTrue);
    expect(_isSeen('5'), isFalse);
    expect(_isSeen('19'), isFalse);

    // The list goes on under the week, which stays.
    await tester.drag(find.text('Row 9.'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20);
    expect(_isSeen('12'), isTrue);
    expect(_y(tester, 'Row 0.'), lessThan(_folded));
    expect(_isSeen('Row 0.'), isFalse);

    // Back at its top it opens with the next pull.
    await tester.drag(find.text('Row 9.'), const Offset(0, 260));
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20 + 2 * _dayRow);
    expect(_y(tester, 'Row 0.'), _open + 30);
  });

  testWidgets('it folds from the month too, and over a short list', (
    tester,
  ) async {
    await _pump(tester, date: _at(13));
    await tester.drag(find.text('20'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(_y(tester, '13'), 20);
    expect(_y(tester, 'Lunch'), _folded + 30);
    await tester.drag(find.text('13'), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(_y(tester, '13'), 20 + 2 * _dayRow);
  });

  testWidgets(
    'the week stays at the top where the list gives at its end',
    (tester) async {
      await _pump(tester, date: _at(13), monthHead: 24.1);
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.text('Lunch'), const Offset(0, -300));
        for (var j = 0; j < 60; j++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(_y(tester, '13'), lessThan(20.01 + 2 * 48.1));
        }
        await tester.pumpAndSettle();
        expect(_y(tester, '13'), closeTo(20, 0.01));
        expect(_y(tester, 'Lunch'), closeTo(20 + 48.1 + 30, 0.01));
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('it folds where the month leaves hardly any room', (
    tester,
  ) async {
    await _pump(tester, size: const Size(_width, _open + 20));
    await tester.drag(find.text('12'), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20);
    expect(_y(tester, 'On Tuesday, January 12, 2027'), _folded);
  });

  testWidgets('a mouse wheel folds it, and opens it again', (tester) async {
    await _pump(tester);
    final at = tester.getCenter(find.text('Row 3.'));
    await tester.sendEventToBinding(
      PointerScrollEvent(position: at, scrollDelta: const Offset(0, 40)),
    );
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20);
    await tester.sendEventToBinding(
      PointerScrollEvent(position: at, scrollDelta: const Offset(0, -40)),
    );
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20 + 2 * _dayRow);
  });

  testWidgets('folded, another day stays folded with its list at the top', (
    tester,
  ) async {
    final controller = await _pump(tester);
    await _fold(tester);
    await tester.drag(find.text('Row 9.'), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    expect(controller.date, _at(13));
    expect(_y(tester, '13'), 20);
    expect(_y(tester, 'Lunch'), _folded + 30);
  });

  for (final direction in TextDirection.values) {
    testWidgets('folded, a swipe turns to the next week, ${direction.name}', (
      tester,
    ) async {
      final controller = await _pump(tester, direction: direction);
      await _fold(tester);
      final way = direction == TextDirection.ltr ? -1.0 : 1.0;
      final finger = await tester.startGesture(
        tester.getCenter(find.text('12')),
      );
      await finger.moveBy(Offset(way * (kTouchSlop + 1), 0));
      await finger.moveBy(Offset(way * 250, 0));
      await tester.pump();
      // The next week comes beside this one.
      expect([
        for (final day in find.text('19').evaluate())
          tester.getTopLeft(find.byElementPredicate((e) => e == day)).dy,
      ], contains(20));
      expect(_y(tester, 'Row 0.'), _folded + 30);
      await finger.up();
      await tester.pumpAndSettle();
      expect(controller.date, _at(19));
      expect(_y(tester, '19'), 20);
      expect(_y(tester, 'Next 0.'), _folded + 30);
      controller.next();
      await tester.pumpAndSettle();
      expect(controller.date, _at(26));
      controller.previous();
      controller.previous();
      await tester.pumpAndSettle();
      expect(controller.date, _at(12));
    });
  }

  testWidgets('folded, a week of a shorter month is where it belongs', (
    tester,
  ) async {
    final controller = await _pump(tester);
    await _fold(tester);
    controller.date = DateTime(2027, 2, 24);
    await tester.pumpAndSettle();
    expect(_y(tester, '24'), 20);
    expect(_y(tester, 'On Wednesday, February 24, 2027'), _folded);
    // Opened, a swipe turns by months again.
    await tester.drag(find.text('24'), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(_y(tester, '24'), 20 + 3 * _dayRow);
    controller.next();
    await tester.pumpAndSettle();
    expect(controller.date, DateTime(2027, 3, 24));
  });

  testWidgets('the keyboard goes by weeks in a folded month', (tester) async {
    final controller = await _pump(tester);
    await _fold(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.date, _at(19));
    expect(_y(tester, '19'), 20);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pumpAndSettle();
    expect(controller.date, _at(12));
  });

  testWidgets('a row with the focus comes out from under the week', (
    tester,
  ) async {
    await _pump(tester);
    Future<void> press(LogicalKeyboardKey key, int times) async {
      for (var i = 0; i < times; i++) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }
    }

    await press(LogicalKeyboardKey.tab, 2);
    await press(LogicalKeyboardKey.arrowDown, 20);
    expect(_isSeen('Row 20.'), isTrue);
    expect(_y(tester, '12'), 20);
    for (var i = 19; i >= 0; i--) {
      await press(LogicalKeyboardKey.arrowUp, 1);
      expect(_y(tester, 'Row $i.'), greaterThanOrEqualTo(_folded));
    }
    await press(LogicalKeyboardKey.tab, 18);
    expect(_isSeen('Row 18.'), isTrue);
    for (var i = 17; i >= 0; i--) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await press(LogicalKeyboardKey.tab, 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      expect(_y(tester, 'Row $i.'), greaterThanOrEqualTo(_folded));
    }
  });

  testWidgets('a day keeps the focus as the month folds', (tester) async {
    await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final node = FocusManager.instance.primaryFocus;
    await _fold(tester);
    expect(FocusManager.instance.primaryFocus, node);
  });

  testWidgets('a screen reader reads the week, and the rows under it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(find.bySemanticsLabel(RegExp('^Tuesday, January 5')), findsOne);
    await _fold(tester);
    await tester.drag(find.text('Row 9.'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('^Tuesday, January 5')), findsNothing);
    expect(find.semantics.byLabel(RegExp('^Tuesday, January 12')), findsAny);
    expect(find.semantics.byLabel(RegExp('^Row 0')), findsOne);
    semantics.dispose();
  });

  testWidgets('in a wider window the month is whole again', (tester) async {
    await _pump(tester);
    await _fold(tester);
    tester.view.physicalSize = const Size(1100, 700);
    await tester.pumpAndSettle();
    expect(_isSeen('5'), isTrue);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(_width, 700);
    await tester.pumpAndSettle();
    expect(_y(tester, '12'), 20 + 2 * _dayRow);
    expect(tester.takeException(), isNull);
  });

  group('the text of an event', () {
    Future<ScrollableState> hours(WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(900, 500);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(
          RawSchedule<_Event>(
            view: const RawScheduleView.days(2),
            events: [
              (title: 'Night', from: _at(4, 22), to: _at(5, 6)),
              (title: 'Day', from: _at(5, 9), to: _at(5, 17)),
            ],
            slotOf: (event) => RawScheduleSlot(event.from, event.to),
            labelOf: (event) => event.title,
            now: () => _at(5, 10),
            sizes: const RawScheduleSizes(hour: 50),
            eventBuilder: (context, event) => SizedBox.expand(
              child: RawScheduleText(
                extent: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 20, child: Text(event.label)),
                    SizedBox(
                      height: 20,
                      child: Text('${event.label} ${event.startLabel}'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return tester.state<ScrollableState>(
        find.byWidgetPredicate(
          (w) => w is Scrollable && w.axis == Axis.vertical,
        ),
      );
    }

    testWidgets('stays in sight while any of the event is', (tester) async {
      final scroll = await hours(tester);
      final top = tester.getTopLeft(find.byWidget(scroll.widget)).dy;
      Future<double> at(double pixels, String text) async {
        scroll.position.jumpTo(pixels);
        await tester.pump();
        return _y(tester, text) - top;
      }

      // It begins in sight, and is at its time.
      expect(await at(400, 'Day'), 50);
      expect(await at(450, 'Day'), 0);
      expect(await at(600, 'Day'), 0);
      expect(await at(829, 'Day'), 0);
      // Its first line goes out with the end of the event, at 850.
      expect(await at(840, 'Day'), -10);
      // One of the evening before has its end at hand.
      expect(await at(200, 'Night'), 0);
      expect(find.textContaining(RegExp('^Night – 6:00.AM')), findsOne);
      // And back.
      expect(await at(400, 'Day'), 50);
    });
  });
}
