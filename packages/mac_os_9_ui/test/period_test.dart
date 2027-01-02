// Whole weeks, months, quarters and years in the calendar and its fields.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:mac_os_9_ui/src/parts/field_button.dart';

import 'app.dart';

final DateTime _today = DateTime(2026, 11, 12);

void main() {
  // What the app is told, in order.
  late List<DateTime?> told;
  setUp(() => told = []);

  testWidgets("the calendar's button has as much room as others in a field", (
    tester,
  ) async {
    double roomIn(Type field) {
      final button = find.descendant(
        of: find.byType(field),
        matching: find.byType(MacOs9FieldButton),
      );
      return tester.getTopRight(find.byType(field)).dx -
          tester
              .getTopRight(
                find.descendant(
                  of: button,
                  matching: find.byType(MacOs9Paint),
                ),
              )
              .dx;
    }

    await tester.pumpWidget(
      app(
        SizedBox(
          width: 260,
          child: Column(
            children: [
              MacOs9DatePicker(
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                value: _today,
                onChanged: (_) {},
              ),
              const MacOs9PasswordField(),
            ],
          ),
        ),
      ),
    );
    final room = roomIn(MacOs9DatePicker);
    expect(room, roomIn(MacOs9PasswordField));
    // Two pixels are the frame.
    expect(room, greaterThanOrEqualTo(4));
  }, variant: both);

  Widget picker(
    RawCalendarUnit unit, {
    DateTime? value,
    int? firstWeekday,
    bool? showWeekNumbers,
  }) => app(
    Kept<DateTime?>(
      value ?? _today,
      (value, change) => MacOs9DatePicker(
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

  Finder calendar() => find.byType(MacOs9Calendar);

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

  testWidgets('any day of a week chooses all of it', (tester) async {
    await tester.pumpWidget(
      picker(RawCalendarUnit.week, firstWeekday: DateTime.monday),
    );
    await tester.tap(
      find.text('Nov 9 – Nov 15, 2026'),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('19'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(told, [DateTime(2026, 11, 16)]);
  }, variant: both);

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
        app(
          MacOs9Calendar(
            key: UniqueKey(),
            unit: unit,
            firstWeekday: weekday,
            showWeekNumbers: asked,
            selectedDate: _today,
            currentDate: _today,
            onDateChanged: (_) {},
          ),
        ),
      );
      // The week from 9 November.
      expect(
        find.text('46'),
        shows ? findsOneWidget : findsNothing,
        reason: '$weekday $asked $unit',
      );
    }
  }, variant: both);

  testWidgets('a typed range of months goes to the last day', (tester) async {
    MacOs9DateRange? range;
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 220,
          child: MacOs9DateRangePicker(
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2016),
            lastDate: DateTime(2030),
            currentDate: _today,
            value: MacOs9DateRange(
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
      MacOs9DateRange(start: DateTime(2026, 2), end: DateTime(2026, 6, 30)),
    );
  }, variant: desktop);

  testWidgets('a name that has no room takes fewer in a row', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 150,
          child: SingleChildScrollView(
            child: MacOs9Calendar(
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
