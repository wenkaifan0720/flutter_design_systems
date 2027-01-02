# Time picker: `NeumorphicTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`NeumorphicTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`NeumorphicDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`NeumorphicNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`NeumorphicTimePicker(…)`

- `NeumorphicTime? value`: The chosen time; null for none.
- `ValueChanged<NeumorphicTime>? onChanged`: Called with the new time; null disables it.
- `int minuteStep = 5`: The minutes between two choices, such as 5.
- `bool? twentyFour`: Whether it uses a 24-hour clock; null follows the device.
- `String? hourLabel`: The label above the hours; null uses a text in the user's language.
- `String? minuteLabel`: The label above the minutes; null uses a text in the user's language.
- `String? periodLabel`: The label above AM and PM; null uses a text in the user's language.
- `String? errorText`: The error text under it.

Has to be true: `minuteStep > 0 && minuteStep <= 30 && 60 % minuteStep == 0`.

## Its pieces

`NeumorphicTime(hour, minute)`: A time of day.

- `int hour`: The hour, from 0 to 23.
- `int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const NeumorphicTime(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicTimePicker(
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
