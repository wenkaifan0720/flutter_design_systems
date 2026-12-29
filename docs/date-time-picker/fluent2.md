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

- `value, onChanged`: The day and time: 12 November 2026 at 9:00. OK in the popup, Enter in its time, or a field typed complete calls onChanged once; a cleared figure sends null.
- `firstDate, lastDate`: The days it offers: November and December 2026. A day typed outside them puts the field in error.
- `(in a Fluent2FormField)`: The form field gives it its label, its help, and what is wrong (here: no time chosen); the field's error gives the input the danger stroke.
- `invalid`: Whether the value is wrong, drawn as the input's error, outside a form field.
- `today`: Today, marked in the calendar.
- `initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.
- `(look)`: Fluent's input holds the day's and the time's figures, each typed in its place, a focused figure marked in the selection colour and the input under its brand underline; the calendar button at its end opens the date picker's popover (a sheet under a finger on a phone) with the month, the time in an input of its own, and Cancel and OK.

API: [Fluent2DateTimePicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2DateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
