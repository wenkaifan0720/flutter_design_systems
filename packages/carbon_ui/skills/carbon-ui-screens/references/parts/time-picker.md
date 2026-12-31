# Time picker: `CarbonTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`CarbonDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`CarbonNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`CarbonTimeField(…)`

- `required CarbonTime? value`: The time; null while the field is empty.
- `required ValueChanged<CarbonTime?>? onChanged`: Called with the new time; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `bool? alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  CarbonTime? reminder = const CarbonTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonTimeField(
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
