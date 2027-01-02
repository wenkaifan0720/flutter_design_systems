# Time range picker: `FrostedTimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`FrostedTimePicker`](time-picker.md) for a single time.
- [`FrostedDateTimePicker`](date-time-picker.md) for a start and an end on certain days: two of them.

## How it is made

`FrostedTimeRangePicker(…)`

- `required RawTimeRange? value`: The range; null while it isn't complete.
- `required ValueChanged<RawTimeRange?>? onChanged`: Called with the range when both times are complete.
- `String? labelText`: The label above the field, which is also the title of the wheels.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool? alwaysUse24HourFormat`: Whether the times have 24 hours; null uses the setting of the platform.

## Its pieces

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedTimeRangePicker(
            labelText: 'Opening hours',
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
