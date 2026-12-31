# Date-time picker: `ExpressiveDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`ExpressiveDatePicker`](date-picker.md) when the time doesn’t matter.
- [`ExpressiveTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`ExpressiveDateTimePicker(…)`

- `required DateTime? value`: The date and time; null while a part of it is empty.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date and time, or with null while a part of it is empty; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? label`: The label; "Date" when null.
- `String? supportingText`: The help text under it.
- `String? errorText`: The error text under it.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time that the calendar offers while `value` is null; null leaves it empty.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; when null, every day can.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawTimeOfDay(…)`: A time of day without a date, such as 14:30.

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.
- `int second = 0`: The second, from 0 to 59.

Has to be true: `hour >= 0 && hour < 24`; `minute >= 0 && minute < 60`; `second >= 0 && second < 60`.

`RawTimeOfDay.fromDateTime(…)`: The time of day of `time`. Also takes `DateTime time`. Without `hour`, `minute`, `second`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: ExpressiveDateTimePicker(
      label: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
