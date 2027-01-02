// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:flutter/services.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => OneApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => OneDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => OneDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => OneDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
    hasMonthWheels: true,
    // A disc at both ends, and a band between them.
    weekHasEnds: true,
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => OneTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  testWidgets("the month's name opens wheels for the month and the year", (
    tester,
  ) async {
    final told = <DateTime>[];
    await tester.pumpWidget(
      app(
        Center(
          child: OneCalendar(
            firstDate: DateTime(2020, 3),
            lastDate: DateTime(2030, 6, 20),
            selectedDate: DateTime(2026, 11, 12),
            onDateChanged: told.add,
          ),
        ),
        TextDirection.ltr,
      ),
    );
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(OneCalendar));
    await tester.tap(find.bySemanticsLabel('November 2026').last);
    await tester.pumpAndSettle();
    expect(find.byType(OneWheelPicker), findsOneWidget);
    expect(tester.getSize(find.byType(OneCalendar)), size);

    // The first wheel has the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('October 2026').last);
    await tester.pumpAndSettle();
    expect(find.byType(OneWheelPicker), findsNothing);
    expect(told, isEmpty, reason: 'Only a day is a choice.');
    await tester.tap(find.text('31').last);
    expect(told, [DateTime(2026, 10, 31)]);
  });
}
