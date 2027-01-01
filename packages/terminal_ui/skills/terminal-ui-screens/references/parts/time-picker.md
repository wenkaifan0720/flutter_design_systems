# Time picker: `TermTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`TermTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`TermDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`TermNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`TermTimeField(…)`

- `required TermTime? value`: The time; null for none.
- `required ValueChanged<TermTime>? onChanged`: Called with every correct time; null disables it.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `int step = 15`: How many minutes the up and down keys change it by.
- `String? errorText`: The error text under it.

## Its pieces

`TermTime(…)`: A time of the day, for a `TermTimeField`.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  TermTime? reminder = const TermTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermTimeField(
          labelText: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const SizedBox(height: 12),
        Text(
          reminder == null
              ? 'Set a time'
              : "Reminder: ${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}
```
