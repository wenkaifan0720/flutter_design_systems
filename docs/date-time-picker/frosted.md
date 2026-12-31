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

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
