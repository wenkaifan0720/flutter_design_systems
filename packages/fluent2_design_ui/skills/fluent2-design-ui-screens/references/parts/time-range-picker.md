# Time range picker: `Fluent2TimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`Fluent2TimePicker`](time-picker.md) for a single time.
- [`Fluent2DateTimePicker`](date-time-picker.md) for a start and an end on certain days: two of them.
- [`Fluent2Schedule`](schedule.md) to put events beside each other.

## How it is made

`Fluent2TimeRangePicker(…)`

- `required RawTimeRange? value`: The selected range.
- `required ValueChanged<RawTimeRange>? onChanged`: Called with the new range, for the first time once both times are chosen; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `int minuteStep = 30`: The minutes from one time in the lists to the next.
- `bool? use24Hour`: Whether times are written as 14:30 instead of 2:30 PM; the device's setting when null.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its boxes are drawn.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.

Has to be true: `minuteStep > 0 && minuteStep <= 60`.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

Used with it: [`Fluent2FormField`](form-field.md).

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2FormField(
        labelText: 'Opening hours',
        child: Fluent2TimeRangePicker(
          value: hours,
          onChanged: (next) => setState(() => hours = next),
        ),
      ),
    ),
  );
}
```
