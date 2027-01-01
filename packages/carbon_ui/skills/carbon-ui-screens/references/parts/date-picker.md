# Date picker: `CarbonDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`CarbonDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`CarbonDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`CarbonCalendar`](calendar.md) for a month that stays in view.

## How it is made

`CarbonDatePicker(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day that is chosen, or with null when it is cleared; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: days, or whole weeks, months, quarters or years.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: Shown while nothing is chosen, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `DateTime? currentDate`: The day marked as today; null uses the device's date.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the app's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it, and the field shows a week by its number.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen, such as only weekdays; null allows them all.
- `bool clearable = false`: Whether there is a "Clear" button below the calendar.
- `CarbonStyle? calendarStyle`: The style of the calendar, over `CarbonThemeData.calendarStyle`, as `CarbonCalendar.style`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonDatePicker(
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
