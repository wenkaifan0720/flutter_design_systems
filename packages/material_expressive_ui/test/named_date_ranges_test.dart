// Ranges with a name in the date range picker: "Last 7 days".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/named_date_ranges.dart';

Widget _app(Widget child, TextDirection direction) => ExpressiveApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) =>
      Directionality(textDirection: direction, child: app!),
  home: child,
);

void main() {
  testNamedDateRanges(
    app: _app,
    calendar: (tested) => ExpressiveCalendar.range(
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      start: tested.value?.start,
      end: tested.value?.end,
      onChanged: (start, end) => tested.onChanged(RawDateRange(start!, end)),
      namedRanges: tested.namedRanges,
      months: tested.months,
    ),
    field: (tested) => Builder(
      builder: (context) => ExpressiveTextButton(
        onPressed: () async {
          final range = await showExpressiveDateRangePicker(
            context: context,
            firstDate: tested.firstDate,
            lastDate: tested.lastDate,
            currentDate: tested.currentDate,
            initialStart: tested.value?.start,
            initialEnd: tested.value?.end,
            namedRanges: tested.namedRanges,
          );
          if (range != null) {
            tested.onChanged(RawDateRange(range.start, range.end));
          }
        },
        child: const Text('Period'),
      ),
    ),
    opener: find.text('Period'),
    confirm: 'OK',
  );
}
