# Inline calendar: `CivicCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`CivicDateInput`](date-picker.md) for a date in a form.

## How it is made

`CivicCalendar(…)`

- `required RawCalendarController controller`: The shown month, the selected days and the days that can be chosen.
- `ValueChanged<DateTime>? onChanged`: Called with the day that was pressed, or the last day of a named range.
- `int months = 1`: How many months are shown.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by name, such as "Last 7 days", beside or above the months.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  DateTime chosen = DateTime(2026, 11, 12);
  late final dates = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    selectedDate: chosen,
  );
  @override
  void dispose() {
    dates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicCalendar(
        controller: dates,
        onChanged: (day) => setState(() => chosen = day),
      ),
      Text('Chosen: ${_date(chosen)}'),
    ],
  );
}
```
