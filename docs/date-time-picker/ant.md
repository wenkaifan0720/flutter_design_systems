# Date-time picker in Ant Design

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/ant.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/ant.md) for a time that is the same every day.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Schedule a call

The time is chosen beside the calendar, on a phone on wheels of its own.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: AntDatePicker(
      showTime: true,
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next ?? starts),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `showTime`: Whether a time belongs to the day; it is chosen beside the calendar.
- `value`: The day; null while the field is not filled.
- `onChanged`: Called with the day, or null when a part of it is taken away; null turns the field off.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.

API: [AntDatePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
