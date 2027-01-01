# Time picker: `StreamlineTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`StreamlineTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`StreamlineDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`StreamlineNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`StreamlineTimePicker(…)`

- `required StreamlineTimeOfDay? value`: The chosen time.
- `required ValueChanged<StreamlineTimeOfDay>? onChanged`: Called with the chosen time; null disables the field.
- `String? label`: The label above it.
- `String? hintText`: Shown while no time is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `int minuteStep = 1`: The steps of the minutes, a number that divides 60.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `minuteStep > 0 && 60 % minuteStep == 0`.

Used with it: [`StreamlineTimeField`](rows-and-forms.md).

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  StreamlineTimeOfDay? reminder = const StreamlineTimeOfDay(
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
        StreamlineTimeField(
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
