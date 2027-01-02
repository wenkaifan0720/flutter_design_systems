# Date picker: `RetroDesktopDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`RetroDesktopDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`RetroDesktopDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`RetroDesktopCalendar`](calendar.md) for a month that stays in view.

## How it is made

`RetroDesktopDatePicker(…)`

- `DateTime? value`: The chosen day.
- `ValueChanged<DateTime>? onChanged`: Called with the new value; null disables it.
- `DateTime? firstDate`: The first day that can be chosen; null is 1 January 1900.
- `DateTime? lastDate`: The last day that can be chosen; null is 31 December 2100.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? today`: The day that is marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool autofocus = false`: Whether the chosen day takes the focus when the calendar first appears.
- `String? errorText`: The error text under it.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

Used with it: [`RetroDesktopSurface`](page.md).

## Set a due date

Set a due date in November.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopDatePicker(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              value: due,
              onChanged: (next) => setState(() => due = next),
            ),
            const SizedBox(height: 12),
            Text(
              'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
            ),
          ],
        ),
      ),
    ),
  );
}
```
