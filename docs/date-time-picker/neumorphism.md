# Date-time picker in Neumorphism

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/neumorphism.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/neumorphism.md) for a time that is the same every day.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Schedule a call

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    child: NeumorphicDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `labelText`: The field's name: Call starts.
- `value`: The day and time, or null while none is set.
- `onChanged`: Called with the new day and time: once a typed figure changes it, or once OK closes the calendar.
- `firstDate, lastDate`: The first and last days that can be chosen.
- `initialTime`: The time a day picked without one takes: 9:00.
- `field`: A day and a time typed in a field's groove, the figure the keys are on lifted in the quiet tint; the calendar key at the groove's end raises the month and the time in a sheet, where the filled OK sets both.

API: [NeumorphicDateTimePicker](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
