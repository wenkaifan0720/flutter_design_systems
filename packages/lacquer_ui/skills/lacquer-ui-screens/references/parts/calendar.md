# Inline calendar: `LacquerCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`LacquerDatePicker`](date-picker.md) for a date in a form.

## How it is made

`LacquerCalendar(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the day that is chosen; null disables it.
- `DateTime? selectedDate`: The chosen day.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null means that all can.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`LacquerCalendar.range(…)`: A calendar to choose a range, with a press on its first day and one on its last. Also takes `required ValueChanged<LacquerDateRange>? onRangeChanged`, `LacquerDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`LacquerDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerCalendar(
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
