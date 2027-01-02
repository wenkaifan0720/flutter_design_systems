# Time range picker: `Win95TimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`Win95TimeField`](time-picker.md) for a single time.
- [`Win95DatePicker`](date-time-picker.md) for a start and an end on certain days: two of them.
- [`Win95Schedule`](schedule.md) to put events beside each other.

## How it is made

`Win95TimeRangePicker(…)`

- `required RawTimeRange? value`: The range; null for none.
- `required ValueChanged<RawTimeRange?>? onChanged`: Called with the new range, or with null when a part of it is cleared or both times are the same, which is no range; null disables the field.
- `bool? alwaysUse24HourFormat`: Whether it has a 24-hour clock; null is as the user's device and language have it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter.
- `String? labelText`: The label above it.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Its pieces

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95TimeRangePicker(
            labelText: 'Opening hours',
            value: hours,
            onChanged: (next) => setState(() => hours = next ?? hours),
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
