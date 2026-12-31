# Inline calendar: `RetroDesktopCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) for a date in a form.

## How it is made

`RetroDesktopCalendar(…)`

- `RawCalendarController? controller`: Holds what is chosen, the month and the limits, for a range or several days.
- `DateTime? firstDate`: The first day that can be chosen; null with a `controller`.
- `DateTime? lastDate`: The last day that can be chosen; null with a `controller`.
- `DateTime? value`: The chosen day; null with a `controller`.
- `int months = 1`: How many months are beside each other.
- `ValueChanged<DateTime>? onChanged`: Called with the day that is pressed.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `double minDayWidth = 36`: The least width of a day.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopCalendar(controller: schedule),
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
    ),
  );
}
```
