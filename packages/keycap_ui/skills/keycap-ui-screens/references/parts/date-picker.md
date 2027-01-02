# Date picker: `KeycapDateField`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`KeycapDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`KeycapDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`KeycapCalendar`](calendar.md) for a month that stays in view.

## How it is made

`KeycapDateField(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Called with the chosen day; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while no day is chosen; null uses a text in the user's language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `bool Function(DateTime)? selectable`: Whether a day can be chosen; null allows all.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapDateField(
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
