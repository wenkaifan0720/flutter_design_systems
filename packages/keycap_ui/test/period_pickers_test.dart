// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => KeycapApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => KeycapDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => KeycapDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => KeycapTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  testWidgets('the days of a chosen week have the ink of their key', (
    tester,
  ) async {
    final calendar = RawCalendarController(
      unit: RawCalendarUnit.week,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: DateTime(2026, 11, 2),
      selectedDate: DateTime(2026, 11, 16),
    );
    addTearDown(calendar.dispose);
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            width: 340,
            child: KeycapCalendar(controller: calendar, firstWeekday: 1),
          ),
        ),
        TextDirection.ltr,
      ),
    );
    final colors = KeycapTheme.of(tester.element(find.byType(KeycapCalendar)))
        .colors;
    for (var day = 16; day <= 22; day++) {
      expect(
        tester.widget<Text>(find.text('$day')).style!.color,
        colors.accent.legend,
      );
    }
  });
}
