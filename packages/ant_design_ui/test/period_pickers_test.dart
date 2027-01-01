// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ant_design_ui/src/parts/date_picker.dart' show AntTimeColumns;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawDateRange;
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => AntApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => AntDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => AntDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => AntDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
    confirm: 'Confirm',
    hasWheels: true,
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => AntTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  final told = <Object?>[];
  setUp(told.clear);

  Future<void> show(
    WidgetTester tester,
    Widget Function(StateSetter setState) picker, {
    Size window = const Size(900, 700),
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 340,
              child: StatefulBuilder(
                builder: (context, setState) => picker(setState),
              ),
            ),
          ),
        ),
        TextDirection.ltr,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> showTimes(
    WidgetTester tester, {
    RawTimeRange? value,
    Size window = const Size(900, 700),
  }) {
    var now = value;
    return show(
      tester,
      (setState) => AntTimeRangePicker(
        labelText: 'Working hours',
        value: now,
        alwaysUse24HourFormat: true,
        onChanged: (range) {
          told.add(range);
          setState(() => now = range);
        },
      ),
      window: window,
    );
  }

  Future<void> press(WidgetTester tester, Finder at) async {
    // The chosen row is the first in sight, and those before it are above.
    await tester.ensureVisible(at);
    await tester.pumpAndSettle();
    await tester.tap(at, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  // The hour or the minute [text] in the open columns.
  Finder row(String text, {bool isMinute = false}) => find.descendant(
    of: find
        .descendant(
          of: find.byType(AntTimeColumns),
          matching: find.byType(Scrollable),
        )
        .at(isMinute ? 1 : 0),
    matching: find.text(text),
  );

  RawTimeRange range(int from, int to, {int minute = 0}) => RawTimeRange(
    AntTimeOfDay(hour: from, minute: 0),
    AntTimeOfDay(hour: to, minute: minute),
  );

  testWidgets('OK leads from the start to the end, and then closes', (
    tester,
  ) async {
    await showTimes(tester, value: range(9, 17));
    await press(tester, find.text('09'));
    expect(find.text('8 hr'), findsOneWidget);
    await press(tester, row('10'));
    expect(told, [range(10, 17)]);
    await press(tester, find.text('OK'));
    // The end's columns now, and the keys type into the end.
    await press(tester, row('18'));
    expect(told.last, range(10, 18));
    await press(tester, row('05', isMinute: true));
    expect(told.last, range(10, 18, minute: 5));
    expect(find.text('8 hr 5 min'), findsOneWidget);
    await press(tester, find.text('OK'));
    expect(find.byType(AntTimeColumns), findsNothing);
    expect(told, hasLength(3));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the columns are for the time that one types in', (tester) async {
    await showTimes(tester, value: range(9, 17));
    await press(tester, find.text('17'));
    await press(tester, row('16'));
    expect(told, [range(9, 16)]);
    await press(tester, find.text('09').first);
    await press(tester, row('11'));
    expect(told.last, range(11, 16));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a start that passes the end takes it along', (tester) async {
    await showTimes(tester, value: range(9, 10));
    await press(tester, find.text('09'));
    await press(tester, row('12'));
    expect(told, [range(12, 13)]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the same time twice is an error and no value', (tester) async {
    await showTimes(tester, value: range(9, 17));
    await press(tester, find.text('17'));
    await press(tester, row('09'));
    expect(told, [null]);
    expect(find.text('The start and the end are the same'), findsOneWidget);
    await press(tester, row('08'));
    expect(told, [null, range(9, 8)]);
    expect(find.text('next day'), findsOneWidget);
    expect(find.text('23 hr'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a range is typed in one go', (tester) async {
    await showTimes(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final digit in const [
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit0,
    ]) {
      await tester.sendKeyEvent(digit);
      await tester.pumpAndSettle();
    }
    expect(
      told.last,
      const RawTimeRange(
        AntTimeOfDay(hour: 8, minute: 30),
        AntTimeOfDay(hour: 12, minute: 0),
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on a phone both times turn in one sheet', (tester) async {
    await showTimes(tester, value: range(9, 17), window: const Size(390, 800));
    await tester.tap(find.text('09:00 – 17:00'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('End'), findsOneWidget);
    expect(find.text('8 hr'), findsOneWidget);
    await tester.tap(find.text('18').last);
    await tester.pumpAndSettle();
    expect(find.text('9 hr'), findsOneWidget);
    expect(told, isEmpty);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(told, [range(9, 18)]);
    expect(find.text('OK'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a typed range of months ends on the last day', (tester) async {
    await show(
      tester,
      (setState) => AntDateRangePicker(
        labelText: 'Report',
        unit: RawCalendarUnit.month,
        value: AntDateRange(start: DateTime(2026), end: DateTime(2026, 3, 31)),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030, 12, 31),
        onChanged: told.add,
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.text('3')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(told, [
      AntDateRange(start: DateTime(2026), end: DateTime(2026, 4, 30)),
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
