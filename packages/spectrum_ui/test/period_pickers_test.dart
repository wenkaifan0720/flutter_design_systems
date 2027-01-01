// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => SpectrumApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => SpectrumDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => SpectrumDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => SpectrumDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => SpectrumTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    opens: false,
  );
}
