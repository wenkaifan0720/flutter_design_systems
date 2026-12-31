# Date picker: `AuroraDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`AuroraDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`AuroraDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`AuroraCalendar`](calendar.md) for a month that stays in view.

## How it is made

`AuroraDatePicker(…)`

- `required DateTime? value`: The chosen day; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day, or with null when it is cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today; null takes that of the device.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `bool clearable = false`: Whether the calendar has a button that clears the day.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AuroraStyle? calendarStyle`: The style of the calendar, over `AuroraThemeData.calendarStyle`.

## Set a due date

Set a due date in November.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next ?? due),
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
