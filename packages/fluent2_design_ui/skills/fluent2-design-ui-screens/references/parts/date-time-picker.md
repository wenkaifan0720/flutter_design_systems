# Date-time picker: `Fluent2DateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`Fluent2DatePicker`](date-picker.md) when the time doesn’t matter.
- [`Fluent2TimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`Fluent2DateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while there is none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new value once both the day and the time are complete; null disables it.
- `required DateTime firstDate`: The first day that can be picked.
- `required DateTime lastDate`: The last day that can be picked.
- `DateTime? today`: The day marked as today; the current day when null.
- `RawTimeOfDay? initialTime`: The time that the popover starts with while `value` is null; empty when null.
- `bool? alwaysUse24HourFormat`: Whether the time has 24 hours; as the device is set when null.
- `String? semanticLabel`: The name for a screen reader; when null, the label of the form field around it.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its box is drawn.
- `bool invalid = false`: Whether it has a red border for an error.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

Used with it: [`Fluent2FormField`](form-field.md).

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Fluent2FormField(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      validationMessage: _starts == null
          ? 'Choose when the call starts.'
          : null,
      child: Fluent2DateTimePicker(
        value: _starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 10),
        onChanged: (when) => setState(() => _starts = when),
      ),
    ),
  );
}
```
