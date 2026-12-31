# Time picker: `ApplianceTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ApplianceDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ApplianceStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ApplianceTimePicker(…)`

- `required RawTimeOfDay value`: The time.
- `required ValueChanged<RawTimeOfDay>? onChanged`: Called with the new time; null disables it.
- `int minuteStep = 5`: How many minutes a button or an arrow key adds.
- `bool? twentyFourHour`: Whether the time has 24 hours, or 12 with buttons for morning and afternoon.
- `String? semanticLabel`: The name for a screen reader; null uses the label of the `ApplianceField` round it.
- `String? errorText`: The error text under it.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceTimePicker(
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
