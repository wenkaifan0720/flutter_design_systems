# Time picker: `BrutalTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`BrutalDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`BrutalStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`BrutalTimePicker(…)`

- `required BrutalTime value`: The time.
- `required ValueChanged<BrutalTime>? onChanged`: Called with the new time when a wheel stops; null disables the picker.
- `int minuteInterval = 5`: The step of the minutes.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: The error text below the picker, with a red border.

## Its pieces

`BrutalTime(…)`

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const BrutalTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrutalTimePicker(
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
