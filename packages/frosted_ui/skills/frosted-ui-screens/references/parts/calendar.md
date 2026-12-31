# Inline calendar: `FrostedCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`FrostedDatePicker`](date-picker.md) for a date in a form.

## How it is made

`FrostedCalendar(…)`

- `required DateTime firstDate`: The first day that can be selected.
- `required DateTime lastDate`: The last day that can be selected.
- `DateTime? value`: The selected day.
- `ValueChanged<DateTime>? onChanged`: Called with the selected day.
- `DateTime? currentDate`: Today; null uses the clock.
- `int months = 1`: How many months are side by side.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day between the first and the last can be selected.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedCalendar(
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
