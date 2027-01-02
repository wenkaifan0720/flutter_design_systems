# Time range picker: `AntTimeRangePicker`

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [`AntTimePicker`](time-picker.md) for a single time.
- [`AntDatePicker`](date-time-picker.md) for a start and an end on certain days: two of them.
- [`AntSchedule`](schedule.md) to put events beside each other.

## How it is made

`AntTimeRangePicker(…)`

- `required RawTimeRange? value`: The range; null while it isn't complete.
- `required ValueChanged<RawTimeRange?>? onChanged`: Called with the range when both times are complete.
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

`RawTimeRange(start, end)`: A range of times, such as 9:00 to 17:30 for working hours.

- `RawTimeOfDay start`: The time at which it begins.
- `RawTimeOfDay end`: The time at which it ends, which isn't in it any more.

## Set opening hours

Choose when a shop opens and closes. You see how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    AntTimeOfDay(hour: 9, minute: 0),
    AntTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntTimeRangePicker(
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
