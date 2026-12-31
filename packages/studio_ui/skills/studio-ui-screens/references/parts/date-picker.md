# Date picker: `StudioDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`StudioDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`StudioDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`StudioCalendar`](calendar.md) for a month that stays in view.

## How it is made

`StudioDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day the user chose, or with null when the field is cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty; null says "Choose a day" in the user's language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `DateTime? currentDate`: The day marked as today; null uses the date of the device.
- `bool clearable = true`: Whether the field can be cleared.

## Set a due date

Set a due date in November.

```dart
import 'package:studio_ui/studio_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  DateTime? due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(switch (due) {
            final due? =>
              'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
            null => 'No due date',
          }),
        ],
      ),
    ),
  );
}
```
