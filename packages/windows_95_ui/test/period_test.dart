// Whole weeks, months, quarters and years in the calendar and its fields.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

final DateTime _today = DateTime(2026, 11, 12);

void main() {
  // What the app is told, in order.
  late List<DateTime?> told;
  setUp(() => told = []);

  Widget picker(
    RawCalendarUnit unit, {
    DateTime? value,
    int? firstWeekday,
    bool? showWeekNumbers,
  }) => app(
    Kept<DateTime?>(
      value ?? _today,
      (value, change) => Win95DatePicker(
        labelText: 'When:',
        unit: unit,
        firstDate: DateTime(2016, 2, 16),
        lastDate: DateTime(2030, 6, 20),
        currentDate: _today,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        value: value,
        onChanged: (day) {
          told.add(day);
          change(day);
        },
      ),
    ),
  );

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Future<void> altDown(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
  }

  Finder calendar() => find.bySemanticsLabel(RegExp('^Today: '));

  testWidgets('the arrows choose a month at once, Enter keeps it', (
    tester,
  ) async {
    await tester.pumpWidget(picker(RawCalendarUnit.month));
    await press(tester, LogicalKeyboardKey.tab);
    await altDown(tester);
    expect(calendar(), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(told, [DateTime(2026, 10)]);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(told.last, DateTime(2026, 7));
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(calendar(), findsNothing);
    expect(valueOf<DateTime?>(tester), DateTime(2026, 7));
  }, variant: desktop);

  testWidgets('Escape brings back the month from before', (tester) async {
    await tester.pumpWidget(picker(RawCalendarUnit.month));
    await press(tester, LogicalKeyboardKey.tab);
    await altDown(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(told, [DateTime(2026, 12)]);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(calendar(), findsNothing);
    expect(valueOf<DateTime?>(tester), _today);
  }, variant: desktop);

  testWidgets('Home and End go to the first and the last one of the page', (
    tester,
  ) async {
    for (final (unit, first, last) in [
      (RawCalendarUnit.month, DateTime(2026), DateTime(2026, 12)),
      (RawCalendarUnit.quarter, DateTime(2026), DateTime(2026, 10)),
      (RawCalendarUnit.year, DateTime(2016), DateTime(2027)),
    ]) {
      told.clear();
      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: picker(unit)),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await altDown(tester);
      await press(tester, LogicalKeyboardKey.home);
      await press(tester, LogicalKeyboardKey.end);
      expect(told.toSet(), {first, last}, reason: '$unit');
      await press(tester, LogicalKeyboardKey.escape);
    }
  }, variant: desktop);

  testWidgets('a month can be typed', (tester) async {
    await tester.pumpWidget(picker(RawCalendarUnit.month));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.digit8);
    await tester.pump();
    expect(told, [DateTime(2026, 8)]);
  }, variant: desktop);

  testWidgets('a field that is not typed opens where the mouse presses it', (
    tester,
  ) async {
    await tester.pumpWidget(picker(RawCalendarUnit.quarter));
    expect(find.text('Q4 2026'), findsOneWidget);
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('Q4 2026')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(calendar(), findsOneWidget);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(calendar(), findsOneWidget, reason: 'It closed as it was let go.');
    await tester.tap(find.text('Q2'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(told, [DateTime(2026, 4)]);
    expect(calendar(), findsNothing);
    expect(find.text('Q2 2026'), findsOneWidget);
  }, variant: desktop);

  testWidgets('any day of a week chooses all of it, the mouse held too', (
    tester,
  ) async {
    await tester.pumpWidget(
      picker(RawCalendarUnit.week, firstWeekday: DateTime.monday),
    );
    await tester.tap(
      find.text('Nov 9 – Nov 15, 2026'),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('5').first),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(find.text('19')));
    await tester.pump();
    expect(told, isEmpty);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(told, [DateTime(2026, 11, 16)]);
  }, variant: desktop);

  testWidgets('weeks from Monday on have numbers, others when asked', (
    tester,
  ) async {
    for (final (weekday, asked, unit, shows) in [
      (DateTime.monday, null, RawCalendarUnit.week, true),
      (DateTime.sunday, null, RawCalendarUnit.week, false),
      (DateTime.monday, false, RawCalendarUnit.week, false),
      (DateTime.monday, null, RawCalendarUnit.day, false),
      (DateTime.monday, true, RawCalendarUnit.day, true),
    ]) {
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: picker(unit, firstWeekday: weekday, showWeekNumbers: asked),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await altDown(tester);
      expect(calendar(), findsOneWidget);
      // The week from 9 November.
      expect(
        find.text('46'),
        shows ? findsOneWidget : findsNothing,
        reason: '$weekday $asked $unit',
      );
      await press(tester, LogicalKeyboardKey.escape);
    }
  }, variant: desktop);

  testWidgets('the year over the months has its two buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(picker(RawCalendarUnit.month));
    await press(tester, LogicalKeyboardKey.tab);
    await altDown(tester);
    await tester.tap(find.text('2026').last, kind: PointerDeviceKind.mouse);
    await tester.pump();
    final year = find.semantics.byPredicate(
      (node) => node.getSemanticsData().increasedValue == '2027',
    );
    expect(year, findsOne);
    tester.semantics.increase(year);
    await tester.pump();
    expect(told, [DateTime(2027, 11)]);
    semantics.dispose();
  }, variant: desktop);

  testWidgets('a typed range of months goes to the last day', (tester) async {
    Win95DateRange? range;
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 220,
          child: Win95DateRangePicker(
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2016),
            lastDate: DateTime(2030),
            currentDate: _today,
            value: Win95DateRange(
              start: DateTime(2026, 2),
              end: DateTime(2026, 4, 30),
            ),
            onChanged: (next) => range = next,
          ),
        ),
      ),
    );
    // The first month, its year, the last month.
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    await press(tester, LogicalKeyboardKey.digit6);
    await tester.pump();
    expect(
      range,
      Win95DateRange(start: DateTime(2026, 2), end: DateTime(2026, 6, 30)),
    );
  }, variant: desktop);

  testWidgets('a name that has no room takes fewer in a row', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 150,
          child: SingleChildScrollView(
            child: Win95Calendar(
              unit: RawCalendarUnit.month,
              selectedDate: null,
              currentDate: _today,
              onDateChanged: (_) {},
            ),
          ),
        ),
        textScale: 3,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Mar')).dy,
      greaterThan(tester.getTopLeft(find.text('Jan')).dy),
    );
  }, variant: phone);
}
