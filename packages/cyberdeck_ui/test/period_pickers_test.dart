// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => CyberdeckApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => CyberdeckDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => CyberdeckDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      // It gives the start first.
      onChanged: (range) {
        if (range!.isComplete) tested.onChanged(range);
      },
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => CyberdeckTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );
}
