# Date picker: `NeumorphicDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`NeumorphicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`NeumorphicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`NeumorphicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`NeumorphicDatePicker(…)`

- `DateTime? value`: The chosen day; null for none.
- `ValueChanged<DateTime>? onChanged`: Called with the chosen day; null disables it.
- `DateTime? firstDate`: The first day that can be chosen; null uses 1 January 1900.
- `DateTime? lastDate`: The last day that can be chosen; null uses 31 December 2100.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool autofocus = false`: Whether the chosen day, or else today, takes the focus when the calendar first appears.
- `String? errorText`: The error text under it.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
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
