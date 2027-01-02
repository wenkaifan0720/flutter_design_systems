# Time picker: `Win95TimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`Win95TimeRangePicker`](time-range-picker.md) for a start and an end.
- [`Win95DatePicker`](date-time-picker.md) for a time on a certain day.
- [`Win95NumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`Win95TimeField(…)`

- `required RawTimeOfDay? value`: The time; null for none.
- `required ValueChanged<RawTimeOfDay?>? onChanged`: Called with the new time, or with null when a part of it is cleared; null disables the field.
- `bool showSeconds = false`: Whether it has seconds.
- `bool? alwaysUse24HourFormat`: Whether it has a 24-hour clock; null is as the user's device and language have it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter.
- `String? labelText`: The label above it.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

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
import 'package:windows_95_ui/windows_95_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  RawTimeOfDay? reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Win95TimeField(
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
