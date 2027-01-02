# Time range picker in IBM Carbon

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/carbon.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/carbon.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/carbon.md) to put events beside each other.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set opening hours

Type the times: Up and Down step the part that has the focus.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    CarbonTime(hour: 9, minute: 0),
    CarbonTime(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CarbonTimeRangePicker(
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

void main() => runApp(
  const CarbonApp(
    home: Center(child: SetOpeningHours()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `value`: The range; null while it isn't complete.
- `alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.
- `errorText`: The error text under it.
- `onChanged`: Called with the range when both times are complete.

API: [CarbonTimeRangePicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTimeRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
