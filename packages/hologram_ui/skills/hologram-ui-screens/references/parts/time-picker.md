# Time picker: `HologramTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`HologramDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`HologramNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`HologramTimeField(…)`

- `required HologramTime? value`: The time; null for an empty field.
- `required ValueChanged<HologramTime?>? onChanged`: Called with the new time; null disables the field.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool? alwaysUse24HourFormat`: Whether it has 24 hours; null follows the platform.
- `String? semanticLabel`: The name for a screen reader, for a field without a label.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});

  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const HologramTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramTimeField(
            labelText: 'Reminder',
            value: reminder,
            onChanged: (next) {
              if (next != null) setState(() => reminder = next);
            },
          ),
          const SizedBox(height: 12),
          // On the same clock as the field.
          Text(
            'Reminder: ${RawWidgetsLocalizations.of(context).formatTimeOfDay(reminder, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
          ),
        ],
      ),
    ),
  );
}
```
