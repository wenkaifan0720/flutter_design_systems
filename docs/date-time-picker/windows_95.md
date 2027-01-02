# Date-time picker in Windows 95

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/windows_95.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/windows_95.md) for a time that is the same every day.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Schedule a call

`showTime` adds the time after the date.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
    child: Win95DatePicker(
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
  const Win95App(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The day, with `showTime` also the time of that day; null for none.
- `onChanged`: Called with the new value, with another `unit` its first day, or with null when a part of the date is cleared; null disables the field.
- `unit`: As `Win95Calendar.unit`.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `showTime`: Whether it has a time, too.
- `currentDate`: The day with a red ring in the calendar; null for the device's date.
- `firstWeekday`: As `Win95Calendar.firstWeekday`.
- `showWeekNumbers`: As `Win95Calendar.showWeekNumbers`.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `labelText`: The label above it.
- `helperText`: A hint below it.
- `errorText`: What is wrong, below it in the place of `helperText`.
- `semanticLabel`: The name for a screen reader, if it has no label.

API: [Win95DatePicker](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95DatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
