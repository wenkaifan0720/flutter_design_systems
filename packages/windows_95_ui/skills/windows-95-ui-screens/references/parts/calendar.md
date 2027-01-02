# Inline calendar: `Win95Calendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`Win95DatePicker`](date-picker.md) for a date in a form.

## How it is made

`Win95Calendar(…)`

- `required DateTime? selectedDate`: The chosen day; null for none.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the new day, or with the first one of a week, a month, a quarter or a year; null disables the calendar.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? firstDate`: The first day that can be chosen; null for the year 1753.
- `DateTime? lastDate`: The last day that can be chosen; null for the year 9999.
- `DateTime? currentDate`: The day with a red ring; null for the device's date.
- `int? firstWeekday`: The first day of a week, such as `DateTime.monday`; null for the language's.
- `bool? showWeekNumbers`: Whether the weeks have their numbers; null for weeks from Monday on that are chosen whole.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`Win95Calendar.range(…)`: A calendar to choose a range, with a press on its first day and one on its last. Also takes `required Win95DateRange? selectedRange`, `required ValueChanged<Win95DateRange>? onRangeChanged`, `List<RawNamedDateRange> namedRanges = const []`. Without `selectedDate`, `onDateChanged`.

## Its pieces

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

`Win95DateRange(…)`: A range of days, with its first and its last one.

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Win95Calendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: day,
            onDateChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
