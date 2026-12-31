# Time picker: `PolariscopeTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`PolariscopeDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`PolariscopeNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`PolariscopeTimeField(…)`

- `required PolariscopeTimeOfDay? value`: The time.
- `required ValueChanged<PolariscopeTimeOfDay?>? onChanged`: Called with the time when it is complete, and with null when it no longer is; null disables it.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool showSeconds = false`: Whether it has seconds.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  PolariscopeTimeOfDay? reminder = const PolariscopeTimeOfDay(
    hour: 9,
    minute: 30,
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PolariscopeTimeField(
          label: 'Reminder',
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
