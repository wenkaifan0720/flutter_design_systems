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

- `value, onChanged`: The day and time: 12 November 2026 at 9:00. OK in the popup, Enter in its time, or a field typed complete calls onChanged once; a cleared figure sends null.
- `firstDate, lastDate`: The days it offers: November and December 2026. A day typed outside them puts the field in error.
- `labelText, helperText, errorText`: The field's label, its help, and what is wrong (here: no time chosen).
- `currentDate`: Today, marked in the calendar.
- `initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.
- `(look)`: A field's recessed glass holds the day's and the time's figures, each typed in its place, the one the keys hold on the selection's tint; the round glass calendar button at its end raises the date picker's card with the month, the time in a glass of its own, and Cancel and OK.

API: [FrostedDateTimePicker](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
