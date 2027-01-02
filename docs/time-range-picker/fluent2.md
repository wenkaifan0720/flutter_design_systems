# Time range picker in Fluent

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/fluent2.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/fluent2.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/fluent2.md) to put events beside each other.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Set opening hours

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: SetOpeningHours()),
  ),
);
```

## Parameters

- `value`: The selected range.
- `minuteStep`: The minutes from one time in the lists to the next.
- `use24Hour`: Whether times are written as 14:30 instead of 2:30 PM; the device's setting when null.
- `invalid`: Whether it has a red border for an error.
- `onChanged`: Called with the new range, for the first time once both times are chosen; null disables it.

API: [Fluent2TimeRangePicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TimeRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
