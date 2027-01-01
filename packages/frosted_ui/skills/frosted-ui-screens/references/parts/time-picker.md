# Time picker: `FrostedTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`FrostedTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`FrostedDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`FrostedNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`FrostedTimePicker(…)`

- `FrostedTime? value`: The time.
- `ValueChanged<FrostedTime>? onChanged`: Called with the time when a wheel stops; null disables it.
- `int minuteInterval = 1`: The steps of the minutes: 5 shows 00, 05, 10.
- `String? errorText`: The error message below it; null for none.

Has to be true: `minuteInterval > 0 && 60 % minuteInterval == 0`.

## Its pieces

`FrostedTime(…)`: A time of day, without a dependency on Material.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

`FrostedTime.fromDateTime(…)`: The time of `value`. Also takes `DateTime value`. Without `hour`, `minute`.

`FrostedTime.now(…)`: The current time. Without `hour`, `minute`.

## Set a reminder time

Move the reminder from 09:30 to another time.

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
