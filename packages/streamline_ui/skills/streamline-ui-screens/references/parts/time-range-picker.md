# Time range picker: `StreamlineTimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`StreamlineTimePicker`](time-picker.md) for a single time.
- [`StreamlineDateTimePicker`](date-time-picker.md) for a start and an end on certain days: two of them.

## How it is made

`StreamlineTimeRangePicker(…)`

- `required RawTimeRange? value`: The range; null while it isn't complete.
- `required ValueChanged<RawTimeRange?>? onChanged`: Called with the range when both times are complete.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `int minuteStep = 1`: The steps of the minutes on the wheels, a number that divides 60.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

Has to be true: `minuteStep > 0 && 60 % minuteStep == 0`.

## Its pieces

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    StreamlineTimeOfDay(hour: 9, minute: 0),
    StreamlineTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamlineTimeRangePicker(
            label: 'Opening hours',
            value: hours,
            onChanged: (next) => setState(() => hours = next),
          ),
          const SizedBox(height: 12),
          Text(switch (hours) {
            null => 'Choose when the shop opens and closes',
            RawTimeRange(endsNextDay: true) => 'The shop closes the next day',
            _ => 'The shop closes the same day',
          }),
        ],
      ),
    ),
  );
}
```
