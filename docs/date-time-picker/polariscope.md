# Date-time picker in Polariscope

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/polariscope.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/polariscope.md) for a time that is the same every day.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Schedule a call

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: PolariscopeDateTimePicker(
      label: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen day and time.
- `onChanged`: Called with the chosen day and time; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `label`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen.
- `alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `focusNode`: The focus node; null creates one.

API: [PolariscopeDateTimePicker](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
