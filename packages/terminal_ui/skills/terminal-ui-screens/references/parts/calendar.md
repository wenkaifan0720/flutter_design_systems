# Inline calendar: `TermCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`TermDatePicker`](date-picker.md) for a date in a form.

## How it is made

`TermCalendar(…)`

- `required RawCalendarController controller`: The month that is shown and what is chosen.
- `ValueChanged<DateTime>? onChanged`: Called with the day that is chosen.
- `int months = 1`: How many months are side by side.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their name, such as "Last 7 days".
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermCalendar(controller: schedule),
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
