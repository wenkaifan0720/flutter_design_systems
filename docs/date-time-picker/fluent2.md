# Date-time picker in Fluent

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/fluent2.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/fluent2.md) for a time that is the same every day.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Schedule a call

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2FormField(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      validationMessage: _starts == null
          ? 'Choose when the call starts.'
          : null,
      child: Fluent2DateTimePicker(
        value: _starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 10),
        onChanged: (when) => setState(() => _starts = when),
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The day and the time; null while there is none.
- `onChanged`: Called with the new value once both the day and the time are complete; null disables it.
- `firstDate`: The first day that can be picked.
- `lastDate`: The last day that can be picked.
- `invalid`: Whether it has a red border for an error.
- `today`: The day marked as today; the current day when null.
- `initialTime`: The time that the popover starts with while `value` is null; empty when null.
- `alwaysUse24HourFormat`: Whether the time has 24 hours; as the device is set when null.

API: [Fluent2DateTimePicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2DateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
