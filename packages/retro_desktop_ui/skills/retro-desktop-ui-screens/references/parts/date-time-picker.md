# Date-time picker: `RetroDesktopDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) when the time doesn’t matter.
- [`RetroDesktopTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`RetroDesktopDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while one of the numbers is empty.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time, or with null when a number is emptied; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time that the calendar offers without a `value`; null leaves it empty.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, for a field without a `labelText`.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.
- `bool Function(DateTime)? selectable`: Whether a day between `firstDate` and `lastDate` can be chosen; null for all.
- `bool? alwaysUse24HourFormat`: Whether the time is written with 24 hours; null follows the device.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

Used with it: [`RetroDesktopSurface`](page.md).

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopDateTimePicker(
        labelText: 'Call starts',
        value: starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (next) => setState(() => starts = next),
      ),
    ),
  );
}
```
