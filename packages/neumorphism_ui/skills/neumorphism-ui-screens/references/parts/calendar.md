# Inline calendar: `NeumorphicCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`NeumorphicDatePicker`](date-picker.md) for a date in a form.

## How it is made

`NeumorphicCalendar(…)`

- `RawCalendarController? controller`: Holds the chosen days, the month and the limits.
- `DateTime? firstDate`: The first day that can be chosen, without a `controller`.
- `DateTime? lastDate`: The last day that can be chosen, without a `controller`.
- `DateTime? initialDate`: The day that is chosen at first, without a `controller`.
- `int months = 1`: How many months show side by side.
- `ValueChanged<DateTime>? onChanged`: Called with the day that the user chose.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen, without a `controller`: a day, or a whole week, month, quarter or year.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool autofocus = false`: Whether the chosen day, or else today, takes the focus when the calendar first appears.

Has to be true: `months >= 1`; `(firstWeekday ?? 1) >= 1 && (firstWeekday ?? 7) <= 7`; `controller != null || (firstDate != null && lastDate != null)`.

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

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicCalendar(controller: schedule),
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
