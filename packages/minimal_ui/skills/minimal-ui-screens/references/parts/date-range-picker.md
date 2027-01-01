# Date range picker: `MinimalDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) for a single day.
- [`MinimalDatePicker`](month-picker.md) for a single month, quarter, year or week.
- [`MinimalRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`MinimalDateRangePicker(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawDateRange? value`: The chosen range; null shows `hintText`.
- `ValueChanged<RawDateRange>? onChanged`: Called with the range when its end is chosen; null disables it.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What it is a range of: days, or whole weeks, months, quarters or years.
- `String? labelText`: The label above it, also the name for a screen reader.
- `String? hintText`: Shown while `value` is null; `MinimalLocalizations.choose` when null.
- `DateTime? currentDate`: The day marked as today; null uses the device's date.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses the language's.
- `bool? showWeekNumbers`: Whether the number of each week stands beside it.
- `bool Function(DateTime)? selectable`: Which days between `firstDate` and `lastDate` can be chosen; null for all.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges that can be chosen by name, such as "Last 7 days".
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the range is wrong: the border is red, without an error text.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RawDateRange(start, end)`: A range of days from `start` to `end`, both included.

- `DateTime start`: The first day.
- `DateTime? end`: The last day; null while only the start is selected.

`RawNamedDateRange(label, rangeOf)`: A range of days with a name, such as "Last 7 days", for `RawNamedDateRanges`.

- `String label`: The name.
- `RawDateRange Function(DateTime, int) rangeOf`: Returns the days, from today and the first day of the week (`DateTime.monday` to `DateTime.sunday`).

`RawNamedDateRange.today(…)`: Today. Without `rangeOf`.

`RawNamedDateRange.yesterday(…)`: Yesterday. Without `rangeOf`.

`RawNamedDateRange.lastDays(…)`: The last `days` days, including today. Also takes `int days`. Without `rangeOf`. Has to be true: `days > 0`.

`RawNamedDateRange.thisWeek(…)`: This whole week. Without `rangeOf`.

`RawNamedDateRange.lastWeek(…)`: The whole week before this one. Without `rangeOf`.

`RawNamedDateRange.thisMonth(…)`: This whole month. Without `rangeOf`.

`RawNamedDateRange.lastMonth(…)`: The whole month before this one. Without `rangeOf`.

`RawNamedDateRange.thisQuarter(…)`: This whole quarter, such as January to March. Without `rangeOf`.

`RawNamedDateRange.lastQuarter(…)`: The whole quarter before this one. Without `rangeOf`.

`RawNamedDateRange.thisYear(…)`: This whole year. Without `rangeOf`.

`RawNamedDateRange.lastYear(…)`: The whole year before this one. Without `rangeOf`.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  RawDateRange? stay;

  String bookingSummary(BuildContext context) {
    final start = stay?.start;
    final end = stay?.end;
    if (start == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    if (end == null) return 'Arrival: ${dates.formatMediumDate(start)}';
    return 'Stay: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 12),
          Text(bookingSummary(context)),
        ],
      ),
    ),
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class NamedRanges extends StatefulWidget {
  const NamedRanges({super.key});
  @override
  State<NamedRanges> createState() => _NamedRangesState();
}

class _NamedRangesState extends State<NamedRanges> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);
  static final ranges = [
    const RawNamedDateRange.today('Today'),
    RawNamedDateRange.lastDays(7, 'Last 7 days'),
    RawNamedDateRange.lastDays(30, 'Last 30 days'),
    const RawNamedDateRange.thisMonth('This month'),
    const RawNamedDateRange.lastMonth('Last month'),
  ];

  RawDateRange? period;

  String shown(BuildContext context) {
    final start = period?.start;
    final end = period?.end;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Period',
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: period,
            namedRanges: ranges,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
```

## Choose whole months

A budget runs over months, not days. Press August and then October: your app gets August 1 to October 31.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class MonthRange extends StatefulWidget {
  const MonthRange({super.key});
  @override
  State<MonthRange> createState() => _MonthRangeState();
}

class _MonthRangeState extends State<MonthRange> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  RawDateRange? months;

  String shown(BuildContext context) {
    final start = months?.start;
    final end = months?.end;
    if (start == null || end == null) return 'Choose the first month';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Months',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2024),
            lastDate: DateTime(2026, 12, 31),
            currentDate: today,
            value: months,
            onChanged: (next) => setState(() => months = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
```
