# Time picker: `Fluent2TimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`Fluent2TimeRangePicker`](time-range-picker.md) for a start and an end.
- [`Fluent2DateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`Fluent2SpinButton`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`Fluent2TimePicker(…)`

- `required ValueChanged<Fluent2Time>? onChanged`: Called with the new value; null disables it.
- `Fluent2Time? value`: The selected time.
- `String? semanticLabel`: The name for a screen reader.
- `int minuteStep = 30`: The minutes from one time in the list to the next.
- `bool? use24Hour`: Whether times are written as 14:30 instead of 2:30 PM; the device's setting when null.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its box is drawn.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.

Has to be true: `minuteStep > 0 && minuteStep <= 60`.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2Time(hour, minute)`: A time of the day.

- `int hour`: The hour, from 0 to 23.
- `int minute`: The minute, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const Fluent2Time(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2TimePicker(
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
