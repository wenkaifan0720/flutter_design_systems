# Date picker: `CyberdeckDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`CyberdeckDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`CyberdeckDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`CyberdeckCalendar`](calendar.md) for a month that stays in view.

## How it is made

`CyberdeckDatePicker(…)`

- `required DateTime? value`: The chosen day; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null takes that of the app's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while there is no `value`; null takes `RawPickerWords.datePickerHelpText`, in the app's language.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while there is no `value`, in place of `hintText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `CyberdeckStyle? calendarStyle`: The style of its calendar, as `CyberdeckCalendar.style`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) {
              if (next != null) setState(() => due = next);
            },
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
