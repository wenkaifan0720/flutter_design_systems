# Time picker: `GlossTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`GlossDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`GlossStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`GlossTimePicker(…)`

- `String? errorText`: The error text under it.
- `required GlossTime value`: The chosen time.
- `required ValueChanged<GlossTime>? onChanged`: Called with the time chosen; null disables it.
- `int minuteInterval = 5`: The step between minutes.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`GlossTime(…)`

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const GlossTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlossTimePicker(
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
