# Date-time picker: `MinimalDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) when the time doesn’t matter.
- [`MinimalTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`MinimalDateTimePicker(…)`

- `required String labelText`: The label above it.
- `required DateTime? value`: The date and time; null while a part of it is empty.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date and time, or with null when a field is cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time the calendar offers while `value` is null; null leaves it empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; the border turns red.
- `DateTime? currentDate`: The day marked as today; null marks none.
- `bool Function(DateTime)? selectable`: Which days between `firstDate` and `lastDate` can be chosen in the calendar; null for all.
- `bool use24HourFormat = true`: Whether it shows 24 hours instead of AM and PM.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
import 'package:minimal_ui/minimal_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: MinimalDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
