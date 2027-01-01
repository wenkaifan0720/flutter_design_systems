# Date picker: `FrostedDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`FrostedDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`FrostedDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`FrostedCalendar`](calendar.md) for a month that stays in view.

## How it is made

`FrostedDatePicker(…)`

- `DateTime? value`: The selected day.
- `ValueChanged<DateTime>? onChanged`: Called with the pressed day, or with the first day of the pressed week, month, quarter or year; null disables it.
- `DateTime? firstDate`: The first day that can be selected; null for no limit.
- `DateTime? lastDate`: The last day that can be selected; null for no limit.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is selected: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: Today; null uses the clock.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the reader's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `ValueChanged<DateTime>? onDisplayedMonthChanged`: Called with the first day of the month when another month is shown.
- `String? errorText`: The error message below it; null for none.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
