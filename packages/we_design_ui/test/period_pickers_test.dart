// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:flutter/services.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => WeApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => WeDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => WeDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => WeDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
    confirm: 'OK',
    hasWheels: true,
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => WeTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  testWidgets('two months under a narrow field keep their width', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            child: WeDateRangePicker(
              labelText: 'Stay',
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              value: WeDateRange(
                start: DateTime(2026, 11, 9),
                end: DateTime(2026, 11, 20),
              ),
              onChanged: (_) {},
            ),
          ),
        ),
        TextDirection.ltr,
      ),
    );
    await tester.tap(find.byType(WeDateRangePicker));
    await tester.pumpAndSettle();
    expect(find.text('18'), findsNWidgets(2));
    expect(
      tester.getCenter(find.text('19').first).dx -
          tester.getCenter(find.text('18').first).dx,
      greaterThanOrEqualTo(36),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a phone has wheels for a month', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final told = <DateTime?>[];
    await tester.pumpWidget(
      app(
        WeDatePicker(
          labelText: 'Period',
          unit: RawCalendarUnit.month,
          firstDate: DateTime(2020, 3, 10),
          lastDate: DateTime(2026, 11, 20),
          value: DateTime(2026, 10),
          onChanged: told.add,
        ),
        TextDirection.ltr,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('October 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(WeWheelPicker), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    // December is after the last month.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(told, [DateTime(2026, 11)]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
