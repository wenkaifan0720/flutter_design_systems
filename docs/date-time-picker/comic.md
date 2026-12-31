# Date-time picker in Comic

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/comic.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/comic.md) for a time that is the same every day.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Schedule a call

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicDateTimePicker(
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
  const ComicApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The day and time; null while a part of it is empty.
- `onChanged`: Called with the day and time once both are complete, and with null when a part is deleted; null disables the field.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label above it, also the title of the dialog.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `currentDate`: The day marked as today; the device's date when null.
- `initialTime`: The time the dialog offers while `value` is null; null leaves it empty.
- `alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.

API: [ComicDateTimePicker](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
