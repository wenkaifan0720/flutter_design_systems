# Time picker: `CivicTimeInput`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`CivicTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`CivicDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`CivicNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`CivicTimeInput(…)`

- `required RawTimeOfDay? value`: The time; null for none.
- `required ValueChanged<RawTimeOfDay?>? onChanged`: Called with the time when it is complete, and with null when a part of it is deleted.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label, such as an example.
- `String? errorText`: The error text; null when there is no error.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device or the language does when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
import 'package:civic_ui/civic_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  RawTimeOfDay? reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: reminder,
        onChanged: (next) => setState(() => reminder = next),
      ),
      Text(switch (reminder) {
        null => 'No reminder set',
        final time =>
          'Reminder at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
    ],
  );
}
```
