// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => BrutalApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => BrutalDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => BrutalDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => BrutalDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => BrutalTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  testWidgets('with a clock of 12 hours AM and PM can be chosen', (
    tester,
  ) async {
    RawTimeRange? told;
    await tester.pumpWidget(
      app(
        Center(
          child: BrutalTimeRangePicker(
            labelText: 'Hours',
            value: const RawTimeRange(
              RawTimeOfDay(hour: 9, minute: 0),
              RawTimeOfDay(hour: 17, minute: 30),
            ),
            alwaysUse24HourFormat: false,
            onChanged: (range) => told = range,
          ),
        ),
        TextDirection.ltr,
      ),
    );
    await tester.tap(
      find.bySemanticsLabel(RegExp('time', caseSensitive: false)).last,
    );
    await tester.pumpAndSettle();
    final wheels = find.byType(BrutalTimePicker);
    expect(find.descendant(of: wheels, matching: find.text('AM')), findsOne);
    await tester.tap(find.descendant(of: wheels, matching: find.text('PM')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(told!.start, const RawTimeOfDay(hour: 21, minute: 0));
  });
}
