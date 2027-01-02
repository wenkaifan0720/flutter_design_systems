# Date picker: `MacOs9DatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`MacOs9DateRangePicker`](date-range-picker.md) for a first and a last day.
- [`MacOs9Calendar`](calendar.md) for a month that stays in view.

## How it is made

`MacOs9DatePicker(…)`

- `required DateTime? value`: The date, with its time where `showTime` is true; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date, with another `unit` its first day, or with null when a part of it is cleared; null disables the field.
- `required DateTime firstDate`: The first date that can be chosen.
- `required DateTime lastDate`: The last date that can be chosen.
- `bool showTime = false`: Whether the time is chosen too.
- `bool? alwaysUse24HourFormat`: Whether the hours go from 0 to 23; null for what the device and the language use.
- `DateTime? currentDate`: The day that is marked as today; null for the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `String? labelText`: The label before it.
- `String? helperText`: What helps to fill it in, in small letters under the field.
- `String? errorText`: What is wrong with the date, in red under the field.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `MacOs9Style? calendarStyle`: The calendar's style, over `MacOs9ThemeData.calendarStyle`.
- As in `MacOs9Calendar`: `unit`, `firstWeekday`, `showWeekNumbers`.

Only a day has a time.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DatePicker(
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
