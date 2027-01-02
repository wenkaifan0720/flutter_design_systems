# Date picker: `BrutalDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`BrutalDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`BrutalDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`BrutalCalendar`](calendar.md) for a month that stays in view.

## How it is made

`BrutalDatePicker(…)`

- `required DateTime? value`: The date; null for none.
- `required ValueChanged<DateTime>? onChanged`: Called with the chosen date; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above the field.
- `String? hintText`: The text in the empty field; null uses "Select date" in the user's language.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `Widget? label`: A label of your own, instead of `labelText`.
- `Widget? helper`: A help text of your own, instead of `helperText`.
- `Widget? error`: An error of your own, instead of `errorText`.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; null uses the date of the device.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalDatePicker(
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
