// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core_test/period_pickers.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => ClayApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => ClayDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => ClayDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => ClayDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => ClayTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  group('in its own letters', () {
    setUpAll(() => loadFontManifest(package: 'clay_ui'));
    testWidgets('a range of weeks goes on in a second line', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: SizedBox(
              width: 220,
              child: ClayDateRangePicker(
                labelText: 'Weeks',
                unit: RawCalendarUnit.week,
                firstDate: DateTime(2026),
                lastDate: DateTime(2028),
                value: ClayDateRange(
                  start: DateTime(2027, 1, 3),
                  end: DateTime(2027, 1, 23),
                ),
                onChanged: (_) {},
              ),
            ),
          ),
          TextDirection.ltr,
        ),
      );
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.textContaining('Week 2 of 2027'),
          matching: find.byType(RichText),
        ),
      );
      expect(text.didExceedMaxLines, isFalse);
    });
  });
}
