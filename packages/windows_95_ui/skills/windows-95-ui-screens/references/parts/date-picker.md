# Date picker: `Win95DatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`Win95DateRangePicker`](date-range-picker.md) for a first and a last day.
- [`Win95Calendar`](calendar.md) for a month that stays in view.

## How it is made

`Win95DatePicker(…)`

- `required DateTime? value`: The day, with `showTime` also the time of that day; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new value, with another `unit` its first day, or with null when a part of the date is cleared; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `bool showTime = false`: Whether it has a time, too.
- `bool? alwaysUse24HourFormat`: Whether the time has 24 hours; null follows the device.
- `DateTime? currentDate`: The day with a red ring in the calendar; null for the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `String? labelText`: The label above it.
- `String? helperText`: A hint below it.
- `String? errorText`: What is wrong, below it in the place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, if it has no label.
- `Win95Style? calendarStyle`: The style of the calendar, over `Win95ThemeData.calendarStyle`.
- As in `Win95Calendar`: `unit`, `firstWeekday`, `showWeekNumbers`.

Only a day has a time.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95DatePicker(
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
