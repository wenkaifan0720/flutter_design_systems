# Time range picker in Windows 95

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/windows_95.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/windows_95.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/windows_95.md) to put events beside each other.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Set opening hours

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

void main() => runApp(
  const Win95App(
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
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [Win95TimeRangePicker](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TimeRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
