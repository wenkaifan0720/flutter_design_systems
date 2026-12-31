# Time picker: `AuroraTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`AuroraDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`AuroraNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`AuroraTimeField(…)`

- `required AuroraTimeOfDay? value`: The time; null while it isn't complete.
- `required ValueChanged<AuroraTimeOfDay?>? onChanged`: Called with the new time, or with null while it isn't complete; null disables it.
- `bool showSeconds = false`: Whether it has seconds.
- `bool? alwaysUse24HourFormat`: Whether it has 24 hours; null follows the device.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AuroraTimeOfDay? reminder = const AuroraTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraTimeField(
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
