# Time picker: `MinimalTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`MinimalDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`MinimalNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`MinimalTimePicker(…)`

- `required String labelText`: The label.
- `required DateTime value`: The time, on any date.
- `ValueChanged<DateTime>? onChanged`: Called with the new time, on the date of `value`; null disables it.
- `bool wheel = false`: Whether the columns with hours and minutes stand in the page, instead of a row that opens them.
- `bool use24HourFormat = true`: Whether it shows 24 hours instead of AM and PM.
- `bool confirmSelection = false`: Whether the choice has to be confirmed with Done.
- `Widget? icon`: An icon before the label.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the time is wrong: the border is red, without an error text.

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalTimePicker(
            labelText: 'Reminder',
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
