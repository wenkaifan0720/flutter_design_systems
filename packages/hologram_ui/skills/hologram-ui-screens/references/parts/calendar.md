# Inline calendar: `HologramCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`HologramDatePicker`](date-picker.md) for a date in a form.

## How it is made

`HologramCalendar(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the chosen day; null disables the calendar.
- `DateTime? selectedDate`: The chosen day.
- `DateTime? currentDate`: The day to mark as today; null uses the date of the device.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all days from `firstDate` to `lastDate`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`HologramCalendar.range(…)`: A calendar to choose a range of days: the first tap is its start and the second its end. Also takes `required ValueChanged<HologramDateRange>? onRangeChanged`, `HologramDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`HologramDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});

  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  DateTime? day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HologramCalendar(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              selectedDate: day,
              onDateChanged: (next) => setState(() => this.day = next),
            ),
            const SizedBox(height: 12),
            Text(
              day == null
                  ? 'Choose a day'
                  : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
            ),
          ],
        ),
      ),
    );
  }
}
```
