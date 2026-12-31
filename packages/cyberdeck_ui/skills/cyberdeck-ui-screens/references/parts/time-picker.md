# Time picker: `CyberdeckTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`CyberdeckDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`CyberdeckNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`CyberdeckTimePicker(…)`

- `required RawTimeOfDay? value`: The time; null for none.
- `required ValueChanged<RawTimeOfDay?>? onChanged`: Called with the new time; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `bool? alwaysUse24HourFormat`: Whether it has 24 hours; null follows the platform.
- `String? errorText`: The error text under it.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckTimePicker(
            labelText: 'Reminder',
            value: reminder,
            onChanged: (next) {
              if (next != null) setState(() => reminder = next);
            },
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
