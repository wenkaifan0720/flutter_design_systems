# Time picker: `FrostedTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`FrostedDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`FrostedNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`FrostedTimePicker(…)`

- `FrostedTime? value`: Hour and minute of the reminder.
- `ValueChanged<FrostedTime>? onChanged`: Receives the updated reminder time.
- `int minuteInterval = 1`: The step between the minutes shown.
- `String? errorText`: What is wrong with the time chosen, said and drawn under it in the over text colour; null when nothing is.

## Its pieces

`FrostedTime(…)`

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

`FrostedTime.fromDateTime(…)`: The wall-clock time of `value`. Also takes `DateTime value`. Without `hour`, `minute`.

`FrostedTime.now(…)`: The time now, on this device's clock. Without `hour`, `minute`.

## Set a reminder time

Move the reminder from 09:30 to another time. Some looks present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const FrostedTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedTimePicker(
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
