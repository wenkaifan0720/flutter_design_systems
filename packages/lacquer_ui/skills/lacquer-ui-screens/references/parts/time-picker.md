# Time picker: `LacquerTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`LacquerTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`LacquerDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`LacquerNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`LacquerTimePicker(…)`

- `required LacquerTime value`: The chosen time.
- `required ValueChanged<LacquerTime>? onChanged`: Called with the chosen time; null disables the field.
- `int minuteInterval = 5`: The step between minutes.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text under it; null when there is no error.

Has to be true: `minuteInterval > 0 && 60 % minuteInterval == 0`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LacquerTimePicker(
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
