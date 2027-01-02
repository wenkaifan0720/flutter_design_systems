# Time range picker: `AuroraTimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`AuroraTimeField`](time-picker.md) for a single time.
- [`AuroraDateTimePicker`](date-time-picker.md) for a start and an end on certain days: two of them.

## How it is made

`AuroraTimeRangePicker(…)`

- `required RawTimeRange? value`: The range; null while it isn't complete.
- `required ValueChanged<RawTimeRange?>? onChanged`: Called with the range when both times are complete.
- `bool? alwaysUse24HourFormat`: Whether it has 24 hours; null follows the device.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.

## Its pieces

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    AuroraTimeOfDay(hour: 9, minute: 0),
    AuroraTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AuroraTimeRangePicker(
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
