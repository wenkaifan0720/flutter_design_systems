# Date picker: `ExpressiveDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ExpressiveDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ExpressiveDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ExpressiveCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ExpressiveDatePicker(…)`

- `DateTime? selected`: The chosen day, or null.
- `ValueChanged<DateTime>? onChanged`: Called with the day the user chose; null disables it.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; when null, every day can.
- `int? firstYear`: The first year; 1900 when null.
- `int? lastYear`: The last year; 2100 when null.
- `DateTime? initialMonth`: The month shown first; when null, the one of `selected`, or else of today.
- `ExpressiveDatePickerMode initialMode = ExpressiveDatePickerMode.picker`: Whether it starts with the calendar or with the field.
- `ValueChanged<ExpressiveDatePickerMode>? onModeChanged`: Called when the user changes between the calendar and the field.
- `Widget? title`: The title; "Select date" when null.
- `Widget? headline`: The text above the calendar; the chosen date when null.
- `bool showHeader = true`: Whether the title and the chosen date are shown.
- `bool showModeToggle = true`: Whether there is a button to type the date.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What people choose: a day, or whole weeks, months, quarters or years.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `String? errorText`: The error text under it.

## Its pieces

`ExpressiveDatePickerMode`: `picker`, `input`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            selected: due,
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
