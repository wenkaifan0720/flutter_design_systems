# Time picker: `AntTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`AntTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`AntDatePicker`](date-time-picker.md) for a time on a certain day.
- [`AntInputNumber`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`AntTimePicker(…)`

- `required AntTimeOfDay? value`: The time; null while it isn't complete.
- `required ValueChanged<AntTimeOfDay?>? onChanged`: Called with the time when it is complete, and with null when a part of it is deleted; null disables it.
- `bool showSeconds = false`: Whether it has seconds too.
- `int minuteStep = 1`: How many minutes are between two rows of the list, such as 5.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `String? labelText`: The label.
- `String? hintText`: Shown on a phone while it is empty; "Select time" in the app's language when null.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `AntStyle? popupStyle`: The style of the columns that open, over `AntThemeData.dropdownStyle`.

Has to be true: `minuteStep > 0 && 60 % minuteStep == 0`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AntTimeOfDay? reminder = const AntTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntTimePicker(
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
