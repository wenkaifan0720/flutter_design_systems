# Date-time picker in Streamline

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/streamline.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/streamline.md) for a time that is the same every day.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Schedule a call

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineDateTimePicker(
      label: 'Call starts',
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
  const StreamlineApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen day and time.
- `onChanged`: Called with the chosen day and time; null disables the field.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `label`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `currentDate`: The day marked as today; null uses the device's date.
- `selectableDayPredicate`: Whether a day can be chosen.
- `minuteStep`: The steps of the minutes, a number that divides 60.
- `alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `focusNode`: The focus node; null creates one.

API: [StreamlineDateTimePicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
