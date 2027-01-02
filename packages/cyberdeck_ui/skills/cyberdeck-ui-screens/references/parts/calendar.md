# Inline calendar: `CyberdeckCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`CyberdeckDatePicker`](date-picker.md) for a date in a form.

## How it is made

`CyberdeckCalendar(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? selectedDate`: The day that is chosen at first.
- `RawDateRange? selectedRange`: The range that is chosen at first, with `RawCalendarMode.range`.
- `RawCalendarMode mode = RawCalendarMode.single`: Whether one day, a range or several days can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen, without a `controller`: days, or whole weeks, months, quarters or years.
- `RawCalendarController? controller`: Reads and sets the chosen days and the month from outside.
- `DateTime? currentDate`: The day that is marked as today, without a `controller`; null takes the device's.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null takes that of the app's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges with a name, such as "Last 7 days", for `RawCalendarMode.range`.
- `ValueChanged<DateTime>? onChanged`: Called with the chosen day.
- `ValueChanged<RawDateRange?>? onRangeChanged`: Called with the chosen range.

## Its pieces

`RawCalendarController(…)`: Holds what a calendar shows and what is selected in it.

- `required DateTime firstDate`: The first day that can be selected.
- `required DateTime lastDate`: The last day that can be selected.
- `RawCalendarUnit unit = RawCalendarUnit.day`: Whether a press selects a day, or a whole week, month, quarter or year.
- `RawCalendarMode mode = RawCalendarMode.single`: What the user can select.
- `DateTime? initialMonth`: The month that is shown at first.
- `DateTime? selectedDate`: The selected day, with `RawCalendarMode.single`; null for none.
- `RawDateRange? selectedRange`: The selected range, with `RawCalendarMode.range`; null for none.
- `Iterable<DateTime> selectedDates = const []`: The selected days in order, with `RawCalendarMode.multiple`.
- `bool Function(DateTime)? selectable`: Which days can be selected, within the limits; null allows all.
- `DateTime? currentDate`: Today.

`RawCalendarMode`: `single`, `range`, `multiple`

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

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckCalendar(
            controller: schedule,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: schedule,
            builder: (context, _) {
              final day = schedule.selectedDate;
              return Text(
                day == null
                    ? 'Choose a day'
                    : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
              );
            },
          ),
        ],
      ),
    ),
  );
}
```
