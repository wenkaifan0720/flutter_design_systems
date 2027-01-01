# Time picker: `ExpressiveTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ExpressiveTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`ExpressiveDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ExpressiveNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ExpressiveTimePicker(…)`

- `required ExpressiveTimePickerController controller`: The time.
- `bool vibrant = false`: Whether it has stronger colours and larger fields.
- `ExpressiveTimePickerLayout? layout`: How it is laid out; when null, by the shape of the window.
- `bool autoSwitchToMinute = true`: Whether it goes on to the minutes when the hour is chosen.
- `String? errorText`: The error text under it.

## Its pieces

`ExpressiveTimeInput(…)`: Two fields to type the hour and the minutes.

- `required ExpressiveTimePickerController controller`: The time.
- `bool vibrant = false`: Whether it has stronger colours and larger fields.

`ExpressiveTimePickerController(…)`: The time in a time picker, and which of its values is being changed.

- `int hour = 0`: The hour, from 0 to 23.
- `int minute = 0`: The minute, from 0 to 59.
- `bool is24Hour = false`: Whether it uses a 24-hour clock.

`ExpressiveTimePickerLayout`: `vertical`, `horizontal`

`ExpressiveTimePickerMode`: `dial`, `input`, `scroll`

`ExpressiveTimePickerModeToggle(…)`: The button in a time dialog to change between the clock and typing.

- `required ExpressiveTimePickerMode mode`: What the dialog shows now.
- `required ValueChanged<ExpressiveTimePickerMode> onChanged`: Called with what to show next.
- `bool scroll = false`: Whether it changes between typing and the wheels, not the clock.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  final reminder = ExpressiveTimePickerController(hour: 9, minute: 30);
  var mode = ExpressiveTimePickerMode.dial;

  @override
  void dispose() {
    reminder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveTimePickerModeToggle(
            mode: mode,
            onChanged: (next) => setState(() => mode = next),
          ),
          if (mode == ExpressiveTimePickerMode.input)
            ExpressiveTimeInput(controller: reminder)
          else
            ExpressiveTimePicker(controller: reminder),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: reminder,
            builder: (context, _) => Text(
              "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
            ),
          ),
        ],
      ),
    ),
  );
}
```
