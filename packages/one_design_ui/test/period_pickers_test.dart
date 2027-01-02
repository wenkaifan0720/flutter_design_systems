// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:flutter/services.dart';

import 'support.dart' show colorAt, seen;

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

  for (final unit in const [RawCalendarUnit.day, RawCalendarUnit.week]) {
    testWidgets('the band of a range of ${unit.name}s is one piece, up to the '
        'disc of its last day', (tester) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          Center(
            child: SizedBox(
              // Eight columns of 87.5 pixels: a day is wider than its column.
              width: 350,
              child: OneCalendar.range(
                cells: false,
                unit: unit,
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                firstWeekday: DateTime.monday,
                showWeekNumbers: true,
                selectedRange: OneDateRange(
                  start: DateTime(2026, 11, 9),
                  end: DateTime(2026, 11, 22),
                ),
                onRangeChanged: (_) {},
              ),
            ),
          ),
          TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();
      final picture = await seen(tester);
      // Over the figures, under the edge of the band, and up to the disc.
      final from =
          (tester.getCenter(find.text('17')) - const Offset(0, 12)) * 2;
      final to = (tester.getCenter(find.text('22')).dx - 15) * 2;
      expect({
        for (var x = from.dx; x < to; x++)
          colorAt(tester, picture, Offset(x, from.dy)),
      }, hasLength(1));
    });
  }
}
