// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => RetroDesktopApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => RetroDesktopDatePicker(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      today: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => RetroDesktopDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (range) {
        if (range != null && range.isComplete) tested.onChanged(range);
      },
    ),
    isInPage: true,
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => RetroDesktopTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'Choose',
  );
}
