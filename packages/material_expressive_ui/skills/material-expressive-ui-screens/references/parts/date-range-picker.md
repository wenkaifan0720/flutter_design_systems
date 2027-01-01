# Date range picker: `ExpressiveDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`ExpressiveDatePicker`](date-picker.md) for a single day.
- [`ExpressiveDockedDatePicker`](month-picker.md) for a single month, quarter, year or week.
- [`ExpressiveRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`ExpressiveDateRangePicker(…)`

- `DateTime? start`: The first day of the range, or null.
- `DateTime? end`: The last day of the range, or null.
- `void Function(DateTime?, DateTime?)? onChanged`: Called with the range while the user chooses; the end is null until it is chosen.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; when null, every day can.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by name, such as "Last 7 days", beside or above the calendar.
- `int? firstYear`: The first year; 1900 when null.
- `int? lastYear`: The last year; 2100 when null.
- `DateTime? initialMonth`: The month shown first; when null, the one of `start`, or else of today.
- `ExpressiveDatePickerMode initialMode = ExpressiveDatePickerMode.picker`: Whether it starts with the calendar or with the fields.
- `Widget? title`: The title; "Select dates" when null.
- `bool showModeToggle = true`: Whether there is a button to type the dates.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What people choose: days, or whole weeks, months, quarters or years.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `String? errorText`: The error text under it.

## Its pieces

`ExpressiveDatePickerMode`: `picker`, `input`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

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
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  DateTime? arrival;
  DateTime? departure;

  String bookingSummary(BuildContext context) {
    final start = arrival;
    final end = departure;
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
          ExpressiveDateRangePicker(
            title: Text('Stay dates'),
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            start: arrival,
            end: departure,
            onChanged: (start, end) => setState(() {
              arrival = start;
              departure = end;
            }),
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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

  DateTime? first;
  DateTime? last;

  String shown(BuildContext context) {
    final start = first;
    final end = last;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveDateRangePicker(
            title: const Text('Period'),
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            start: first,
            end: last,
            namedRanges: ranges,
            onChanged: (start, end) => setState(() {
              first = start;
              last = end;
            }),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
```
