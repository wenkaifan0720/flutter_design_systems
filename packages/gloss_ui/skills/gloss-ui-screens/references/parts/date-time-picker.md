# Date-time picker: `GlossDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`GlossDatePicker`](date-picker.md) when the time doesn’t matter.
- [`GlossTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`GlossDateTimePicker(…)`

- `required DateTime? value`: The day and time; null while none is chosen.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day and time once both are complete; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `Widget? label`: The label as a widget, in place of `labelText`.
- `String? labelText`: The label above it.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `String? helperText`: The help text under it.
- `Widget? error`: The error as a widget, in place of `errorText`.
- `String? errorText`: The error text under it.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `RawTimeOfDay? initialTime`: The time the panel starts with while `value` is null; null leaves it empty.
- `bool? alwaysUse24HourFormat`: Whether times are written on a 24-hour clock; null follows the platform.

## Its pieces

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossDateTimePicker(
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
