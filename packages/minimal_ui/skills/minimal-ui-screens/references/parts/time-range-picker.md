# Time range picker: `MinimalTimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`MinimalTimePicker`](time-picker.md) for a single time.
- [`MinimalDateTimePicker`](date-time-picker.md) for a start and an end on certain days: two of them.
- [`MinimalSchedule`](schedule.md) to put events beside each other.

## How it is made

`MinimalTimeRangePicker(…)`

- `String? labelText`: The label above it, also the name for a screen reader.
- `required RawTimeRange? value`: The chosen range.
- `required ValueChanged<RawTimeRange>? onChanged`: Called with the new range; null disables it.
- `String? hintText`: Shown while `value` is null; `MinimalLocalizations.choose` when null.
- `bool use24HourFormat = true`: Whether it shows 24 hours instead of AM and PM.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the range is wrong: the border is red, without an error text.

## Its pieces

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. The field shows how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  var hours = const RawTimeRange(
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
          MinimalTimeRangePicker(
            labelText: 'Opening hours',
            value: hours,
            onChanged: (next) => setState(() => hours = next),
          ),
          const SizedBox(height: 12),
          Text(
            hours.endsNextDay
                ? 'The shop closes the next day'
                : 'The shop closes the same day',
          ),
        ],
      ),
    ),
  );
}
```
