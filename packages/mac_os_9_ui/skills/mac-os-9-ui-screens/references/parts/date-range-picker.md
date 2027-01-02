# Date range picker: `MacOs9DateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`MacOs9DatePicker`](date-picker.md) for a single day.
- [`MacOs9DatePicker`](month-picker.md) for a single month, quarter, year or week.
- [`MacOs9RangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`MacOs9DateRangePicker(…)`

- `required MacOs9DateRange? value`: The range; null for none.
- `required ValueChanged<MacOs9DateRange>? onChanged`: Called with the new range once it has both dates; null disables the field.
- `required DateTime firstDate`: The first date that can be chosen.
- `required DateTime lastDate`: The last date that can be chosen.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges that the user chooses by their name, such as the last 7 days.
- `DateTime? currentDate`: The day that is marked as today; null for the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `String? labelText`: The label before it.
- `String? helperText`: What helps to fill it in, in small letters under the field.
- `String? errorText`: What is wrong with the range, in red under the field.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `MacOs9Style? calendarStyle`: The calendar's style, over `MacOs9ThemeData.calendarStyle`.
- As in `MacOs9Calendar`: `unit`, `firstWeekday`, `showWeekNumbers`.

## Its pieces

`MacOs9DateRange(…)`: A range of days, with its first and its last one.

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  MacOs9DateRange? stay;

  String bookingSummary(BuildContext context) {
    final range = stay;
    if (range == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacOs9DateRangePicker(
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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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

  MacOs9DateRange? period;

  String shown(BuildContext context) {
    final range = period;
    if (range == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacOs9DateRangePicker(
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
