# Date picker: `TermDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`TermDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`TermDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`TermCalendar`](calendar.md) for a month that stays in view.

## How it is made

`TermDatePicker(…)`

- `required DateTime? value`: The chosen day; null for none.
- `required ValueChanged<DateTime>? onChanged`: Called with the day that is chosen; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen; null shows how a date is written, such as "yyyy-mm-dd".
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
```
