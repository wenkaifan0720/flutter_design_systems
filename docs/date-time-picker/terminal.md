# Date-time picker in Terminal

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/terminal.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/terminal.md) for a time that is the same every day.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Schedule a call

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: TermDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `value`: The day with its time; null until both are complete.
- `onChanged`: Called with the new value, or with null when something is removed; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `initialTime`: The time the calendar begins with while there is no `value`; null leaves it empty.

API: [TermDateTimePicker](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
