# Date-time picker in Nothing OS

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/nothing.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/nothing.md) for a time that is the same every day.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Schedule a call

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingDateTimePicker(
      labelText: 'Call starts',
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
  const NothingApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen date and time.
- `onChanged`: Called with the chosen date and time, or null when they are cleared. Null disables the field.
- `firstDate`: The earliest day that can be chosen.
- `lastDate`: The latest day that can be chosen.
- `labelText`: The label above the field.
- `hintText`: The hint shown until a date and time are chosen.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The edge turns red.
- `currentDate`: The day marked as today. Null uses the device's date.
- `selectableDayPredicate`: Decides which days can be chosen.
- `alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.
- `clearable`: Whether the calendar has a button to clear the date and time.
- `focusNode`: The focus node of the field.

API: [NothingDateTimePicker](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
