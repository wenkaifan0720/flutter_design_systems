# Date-time picker in Appliance

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/appliance.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/appliance.md) for a time that is the same every day.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Schedule a call

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceDateTimePicker(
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
  const ApplianceApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The day and time; null when there is none.
- `onChanged`: Called with the new day and time, or null when some of it was deleted; null disables the field.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `currentDate`: The day marked as today; null uses today.
- `initialTime`: The time that the panel shows when `value` is null; with null it is empty, and OK waits until one is typed.
- `alwaysUse24HourFormat`: Whether the time has 24 hours; null follows the platform.

API: [ApplianceDateTimePicker](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
