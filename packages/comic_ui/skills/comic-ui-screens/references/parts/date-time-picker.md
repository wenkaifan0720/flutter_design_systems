# Date-time picker: `ComicDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`ComicDatePicker`](date-picker.md) when the time doesn’t matter.
- [`ComicTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`ComicDateTimePicker(…)`

- `required DateTime? value`: The day and time; null while a part of it is empty.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day and time once both are complete, and with null when a part is deleted; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it, also the title of the dialog.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether it must be filled in.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `ComicTime? initialTime = const ComicTime(9, 0)`: The time the dialog offers while `value` is null; null leaves it empty.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.

## Its pieces

`ComicTime(hour, minute)`: A time of day, on a 24-hour clock.

- `int hour`: The hour, from 0 to 23.
- `int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicDateTimePicker(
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
