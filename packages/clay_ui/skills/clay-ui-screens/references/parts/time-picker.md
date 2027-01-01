# Time picker: `ClayTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ClayTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`ClayDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ClayNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ClayTimePicker(…)`

- `required ClayTime value`: The chosen time.
- `required ValueChanged<ClayTime>? onChanged`: Called with the new time; null disables it.
- `int minuteInterval = 5`: The step between minutes.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it.

Has to be true: `minuteInterval > 0 && 60 % minuteInterval == 0`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:clay_ui/clay_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const ClayTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClayTimePicker(
            semanticLabel: 'Reminder',
            value: reminder,
            onChanged: (next) => setState(() => reminder = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
          ),
        ],
      ),
    ),
  );
}
```
