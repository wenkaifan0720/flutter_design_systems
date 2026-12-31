# Date-time picker in Frosted Glass

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/frosted.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/frosted.md) for a time that is the same every day.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Schedule a call

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    child: FrostedDateTimePicker(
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
  const FrostedApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The day with the time; null for none.
- `onChanged`: Called with the day and the time when both are complete, and with null when one is cleared.
- `firstDate`: The first day that can be selected.
- `lastDate`: The last day that can be selected.
- `labelText`: The label above the field, which is also the title of the calendar.
- `helperText`: The help text below it.
- `errorText`: The error message below it, instead of `helperText`.
- `currentDate`: Today; null uses the clock.
- `initialTime`: The time in the calendar while `value` is null; null leaves it empty, and OK needs one.
- `alwaysUse24HourFormat`: Whether the time has 24 hours; null uses the setting of the platform.

API: [FrostedDateTimePicker](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
