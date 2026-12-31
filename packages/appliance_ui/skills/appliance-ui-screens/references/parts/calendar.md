# Inline calendar: `ApplianceCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`ApplianceDateField`](date-picker.md) for a date in a form.

## How it is made

`ApplianceCalendar(…)`

- `RawCalendarController? controller`: The month and the chosen days.
- `ValueChanged<DateTime>? onChanged`: Called with the day the user chose, after `controller` has it.
- `int months = 1`: How many months stand side by side.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges with a name, as "Last 7 days", to choose beside or above the months; none by default.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether the days take the focus when it first appears.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceCalendar(controller: schedule),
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
