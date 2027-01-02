# Time picker: `StudioTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`StudioTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`StudioDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`StudioStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`StudioTimePicker(…)`

- `required StudioTime value`: The time.
- `required ValueChanged<StudioTime>? onChanged`: Called with the time when a wheel stops; null disables it.
- `int minuteInterval = 5`: The step between the minutes.
- `String? semanticLabel`: The name for a screen reader, which reads "Hour" or "Minute" after it.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.

Has to be true: `minuteInterval > 0 && 60 % minuteInterval == 0`.

## Its pieces

`StudioTime(…)`: A time of day.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:studio_ui/studio_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const StudioTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioTimePicker(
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
