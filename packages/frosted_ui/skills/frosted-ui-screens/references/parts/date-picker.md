# Date picker: `FrostedDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`FrostedDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`FrostedDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`FrostedCalendar`](calendar.md) for a month that stays in view.

## How it is made

`FrostedDatePicker(…)`

- `DateTime? value`: Selected due date.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? currentDate`: Today, for its ring; null asks the device's clock.
- `ValueChanged<DateTime>? onDisplayedMonthChanged`: Hands over the first day of the month shown each time an arrow steps to another (`CalendarDatePicker.onDisplayedMonthChanged`'s role).
- `String? errorText`: What is wrong with the date chosen, said and drawn under it in the over text colour; null when nothing is.

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          FrostedDatePicker(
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
