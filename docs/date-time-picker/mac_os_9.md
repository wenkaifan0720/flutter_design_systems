# Date-time picker in Mac OS 9

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/mac_os_9.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/mac_os_9.md) for a time that is the same every day.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Schedule a call

`showTime` adds the time after the date.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9DatePicker(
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
  const MacOs9App(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The date, with its time where `showTime` is true; null for none.
- `onChanged`: Called with the new date, with another `unit` its first day, or with null when a part of it is cleared; null disables the field.
- `firstDate`: The first date that can be chosen.
- `lastDate`: The last date that can be chosen.
- `showTime`: Whether the time is chosen too.
- `currentDate`: The day that is marked as today; null for the device's date.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `labelText`: The label before it.
- `helperText`: What helps to fill it in, in small letters under the field.
- `errorText`: What is wrong with the date, in red under the field.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9DatePicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
