# Date-time picker: `BrutalDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`BrutalDatePicker`](date-picker.md) when the time doesn’t matter.
- [`BrutalTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`BrutalDateTimePicker(…)`

- `required DateTime? value`: The day and time; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time, or with null when one of them is no longer complete; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above the field.
- `Widget? label`: A label of your own, instead of `labelText`.
- `String? helperText`: The help text below the field.
- `Widget? helper`: A help text of your own, instead of `helperText`.
- `String? errorText`: The error text below the field.
- `Widget? error`: An error of your own, instead of `errorText`.
- `DateTime? currentDate`: The day marked as today; null uses the date of the device.
- `BrutalTime? initialTime = const BrutalTime(hour: 9, minute: 0)`: The time that the calendar starts with while `value` is null; null leaves it empty, so that the user has to type one.
- `bool? alwaysUse24HourFormat`: Whether times have 24 hours; null follows the device.

## Its pieces

`BrutalTime(…)`: A time of day, for a `BrutalTimePicker`.

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: BrutalDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: _starts == null ? 'Choose when the call starts.' : null,
      value: _starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (when) => setState(() => _starts = when),
    ),
  );
}
```
