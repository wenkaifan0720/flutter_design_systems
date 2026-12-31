# Date-time picker in IBM Carbon

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/carbon.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/carbon.md) for a time that is the same every day.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Schedule a call

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: CarbonDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: _starts == null ? 'Choose when the call starts.' : null,
      value: _starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (when) => setState(() => _starts = when),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The date and time; null while a part of it is empty.
- `onChanged`: Called with the new date and time, or with null while it isn't complete; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `currentDate`: The day marked as today; null uses the device's date.
- `initialTime`: The time the calendar offers while `value` is null; null leaves it empty.
- `alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.

API: [CarbonDateTimePicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
