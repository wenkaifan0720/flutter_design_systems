// Weeks, months, quarters and years in the calendars, and a range of times.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart' show RawDateRange;
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => ExpressiveApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    isInPage: true,
    picker: (tested) => ExpressiveCalendar(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstDayOfWeek: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => ExpressiveCalendar.range(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstDayOfWeek: tested.firstWeekday,
      start: tested.value?.start,
      end: tested.value?.end,
      onChanged: (start, end) {
        if (end != null) tested.onChanged(RawDateRange(start!, end));
      },
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => ExpressiveTimeRangePicker(
      label: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    opens: false,
  );

  for (final (unit, shown, next, chosen) in [
    (RawCalendarUnit.week, 'Week 46 of 2026', '17', DateTime(2026, 11, 16)),
    (RawCalendarUnit.month, 'November 2026', 'Dec', DateTime(2026, 12)),
    (RawCalendarUnit.quarter, 'Q4 2026', 'Q3', DateTime(2026, 7)),
    (RawCalendarUnit.year, '2026', '2025', DateTime(2025)),
  ]) {
    testWidgets('a field for a ${unit.name}', (tester) async {
      DateTime? told;
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 320,
              child: ExpressiveDockedDatePicker(
                label: 'Period',
                unit: unit,
                firstDayOfWeek: DateTime.monday,
                currentDate: DateTime(2026, 11, 12),
                value: DateTime(2026, 11, 12),
                onChanged: (day) => told = day,
              ),
            ),
          ),
          TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(shown));
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveCalendar), findsOneWidget);
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
      expect(told, chosen);
      expect(find.byType(ExpressiveCalendar), findsNothing);
    });
  }
}
