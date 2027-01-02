// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => NeumorphicApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => NeumorphicDatePicker(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => NeumorphicDateRangePicker(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      initialDateRange: tested.value,
      onChanged: (range) {
        if (range != null && range.isComplete) tested.onChanged(range);
      },
    ),
    isInPage: true,
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => NeumorphicTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'Choose',
  );

  for (final unit in const [
    RawCalendarUnit.month,
    RawCalendarUnit.quarter,
    RawCalendarUnit.year,
  ]) {
    testWidgets('a chosen ${unit.name} is a hollow with round ends', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Center(
            child: NeumorphicDatePicker(
              unit: unit,
              firstDate: DateTime(2026),
              lastDate: DateTime(2028, 12, 31),
              value: DateTime(2027, 2),
              onChanged: (_) {},
            ),
          ),
          TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();
      final hollow = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .singleWhere((w) => '${w.painter.runtimeType}' == '_Channel');
      final height = tester.getSize(find.byWidget(hollow)).height;
      // The hollow is a little smaller than its place.
      expect((hollow.painter! as dynamic).cap, closeTo(height / 2, 4));
    });
  }
}
