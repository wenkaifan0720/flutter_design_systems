# Inline calendar: `AntCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`AntDatePicker`](date-picker.md) for a date in a form.

## How it is made

`AntCalendar(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the selected day, or the first day of the selected `unit`; null disables it.
- `DateTime? selectedDate`: The selected day, or any day of the selected `unit`; null for none.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What a press chooses: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `int months = 1`: How many months are side by side.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool autofocus = false`: Whether a day takes the focus when it first appears.

`AntCalendar.range(…)`: A calendar to choose a range, with a press on its first day and one on its last. Also takes `required ValueChanged<AntDateRange>? onRangeChanged`, `AntDateRange? selectedRange`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`AntDateRange(…)`: A range of days, from `start` to `end`, including both.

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

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntCalendar(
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
