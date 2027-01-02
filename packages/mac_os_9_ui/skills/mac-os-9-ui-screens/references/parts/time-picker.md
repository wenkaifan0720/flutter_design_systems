# Time picker: `MacOs9TimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`MacOs9TimeRangePicker`](time-range-picker.md) for a start and an end.
- [`MacOs9DatePicker`](date-time-picker.md) for a time on a certain day.
- [`MacOs9NumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`MacOs9TimeField(…)`

- `required MacOs9TimeOfDay? value`: The time; null for none.
- `required ValueChanged<MacOs9TimeOfDay?>? onChanged`: Called with the new time, or with null when a part of it is cleared; null disables the field.
- `bool showSeconds = false`: Whether it has a place for the seconds.
- `bool? alwaysUse24HourFormat`: Whether the hours go from 0 to 23; null for what the device and the language use.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Return.
- `String? labelText`: The label before it.
- `String? helperText`: What helps to fill it in, in small letters under the field.
- `String? errorText`: What is wrong with the time, in red under the field.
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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  MacOs9TimeOfDay? reminder = const MacOs9TimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MacOs9TimeField(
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
