# Time picker: `KeycapTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`KeycapTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`KeycapDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`KeycapStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`KeycapTimePicker(…)`

- `required RawTimeOfDay? value`: The chosen time; null for none.
- `required ValueChanged<RawTimeOfDay>? onChanged`: Called with the new time; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while no time is chosen; null uses a text in the user's language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `int minuteStep = 5`: The minutes between two choices, such as 5.
- `bool well = false`: Whether it looks like a text field and not like a button, for a form with text fields.

Has to be true: `60 % minuteStep == 0`.

## Its pieces

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapTimePicker(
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
