// Weeks, months, quarters and years in the date pickers, and a range of times.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  Widget app(Widget child, TextDirection direction) => GlossApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  );

  testPeriodPickers(
    app: app,
    picker: (tested) => GlossDatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => GlossDateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => GlossDateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => GlossTimeRangePicker(
      labelText: 'Working hours',
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    confirm: 'OK',
  );

  group('in its own letters', () {
    setUpAll(() => loadFontManifest(package: 'gloss_ui'));
    testWidgets('a range of weeks goes on in a second line', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: SizedBox(
              width: 300,
              child: GlossDateRangePicker(
                labelText: 'Weeks',
                unit: RawCalendarUnit.week,
                firstDate: DateTime(2026),
                lastDate: DateTime(2028),
                value: GlossDateRange(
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
