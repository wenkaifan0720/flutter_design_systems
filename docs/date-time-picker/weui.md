# Date-time picker in WeUI

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/weui.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/weui.md) for a time that is the same every day.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Schedule a call

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeDateTimePicker(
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
  const WeApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The selected day and time; null for none.
- `onChanged`: Called with the selected day and time, or null when they are cleared; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `clearable`: Whether the calendar has a button to clear the day and the time.
- `focusNode`: The focus node; null creates one.
- `required`: Whether it must be filled in.
- `calendarStyle`: The style of the calendar, over `WeThemeData.calendarStyle`.

API: [WeDateTimePicker](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
