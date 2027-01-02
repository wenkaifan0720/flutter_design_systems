# Date picker: `HologramDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`HologramDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`HologramDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`HologramCalendar`](calendar.md) for a month that stays in view.

## How it is made

`HologramDatePicker(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime?>? onChanged`: Called with the chosen day, or with null when it is removed; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day to mark as today; null uses the date of the device.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all days from `firstDate` to `lastDate`.
- `bool clearable = false`: Whether there is a button below the calendar to remove the date.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawStyle? calendarStyle`: The style of the calendar, as `HologramCalendar.style`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDatePicker(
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
