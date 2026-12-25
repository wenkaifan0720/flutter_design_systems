# Date-time picker: `FrostedDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`FrostedDatePicker`](date-picker.md) when the time doesn’t matter.
- [`FrostedTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`FrostedDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while none is chosen.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day at the time once both are whole; null turns the field off.
- `required DateTime firstDate`: The earliest day it takes.
- `required DateTime lastDate`: The latest day it takes.
- `String? labelText`: The text over the glass, the field's spoken name and the card's title.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour.
- `DateTime? currentDate`: Today, marked in the calendar.
- `RawTimeOfDay? initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedDateTimePicker(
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
