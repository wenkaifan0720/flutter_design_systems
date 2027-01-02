# Time range picker in Mac OS 9

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/mac_os_9.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/mac_os_9.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/mac_os_9.md) to put events beside each other.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set opening hours

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9TimeRangePicker(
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

void main() => runApp(
  const MacOs9App(
    home: Center(child: SetOpeningHours()),
  ),
);
```

## Parameters

- `value`: The range; null for none.
- `onChanged`: Called with the new range, or with null when a part of it is cleared or both times are the same, which is no range; null disables the field.
- `onEditingComplete`: Called when the user presses Enter.
- `labelText`: The label above it.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9TimeRangePicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TimeRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
