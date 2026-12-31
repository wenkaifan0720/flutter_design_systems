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
- `RawCalendarController? controller`: Reads and sets the chosen days and the month from outside.
- `DateTime? currentDate`: The day that is marked as today, without a `controller`; null takes the device's.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges with a name, such as "Last 7 days", for `RawCalendarMode.range`.
- `ValueChanged<DateTime>? onChanged`: Called with the chosen day.
- `ValueChanged<RawDateRange?>? onRangeChanged`: Called with the chosen range.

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
