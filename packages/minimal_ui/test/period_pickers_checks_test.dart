// What every design system's weeks, months, quarters, years and ranges of times have to do.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => MinimalApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );
  testPeriodPickers(
    app: app,
    picker: (tested) => MinimalDatePicker(
      labelText: 'Period',
      mode: switch (tested.unit) {
        RawCalendarUnit.day => MinimalDatePickerMode.date,
        RawCalendarUnit.week => MinimalDatePickerMode.week,
        RawCalendarUnit.month => MinimalDatePickerMode.month,
        RawCalendarUnit.quarter => MinimalDatePickerMode.quarter,
        RawCalendarUnit.year => MinimalDatePickerMode.year,
      },
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => MinimalDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    confirm: 'Done',
    // Both ends filled, and a band between them.
    weekHasEnds: true,
  );
  testTimeRangePicker(
    app: app,
    picker: (tested) => MinimalTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      use24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'Done',
  );
}
