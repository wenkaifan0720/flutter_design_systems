# Inline calendar: `MinimalCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) for a date in a form.

## How it is made

`MinimalCalendar(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? value`: The chosen day.
- `ValueChanged<DateTime>? onChanged`: Called with the day that is chosen; null only shows the days.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; null uses the device's date.
- `int months = 1`: How many months it shows, side by side where there is room.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses the language's.
- `bool? showWeekNumbers`: Whether the number of each week stands beside it.
- `bool Function(DateTime)? selectable`: Which days between `firstDate` and `lastDate` can be chosen; null for all.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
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
