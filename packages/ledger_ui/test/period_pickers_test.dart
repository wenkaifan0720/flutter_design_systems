// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  // In the square letters of a test the names over a range push the weeks out
  // of a phone at 200 %.
  setUpAll(() => loadFontManifest(package: 'ledger_ui'));

  Widget app(Widget child, TextDirection direction) => LedgerApp(
    currency: 'EUR',
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => LedgerDateField(
      labelText: 'Period',
      calendarUnit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => LedgerDateRangeField(
      labelText: 'Periods',
      calendarUnit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    confirm: 'Done',
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => LedgerTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      use24hFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'Done',
  );
}
