// Ranges with a name in the date range picker: "Last 7 days".
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/named_date_ranges.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  // The ranges stand on the line of the month's name in Clay's own letters.
  setUpAll(() => loadFontManifest(package: 'clay_ui'));
  testNamedDateRanges(
    app: (child, direction) => ClayApp(
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    calendar: (tested) => ClayCalendar.range(
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      selectedRange: _own(tested.value),
      onRangeChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
      namedRanges: tested.namedRanges,
      months: tested.months,
    ),
    field: (tested) => ClayDateRangePicker(
      labelText: 'Period',
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      value: _own(tested.value),
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
      namedRanges: tested.namedRanges,
    ),
  );
}

ClayDateRange? _own(RawDateRange? range) => range == null
    ? null
    : ClayDateRange(start: range.start, end: range.end ?? range.start);
