# Date-time picker in Pixel

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/pixel_art.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/pixel_art.md) for a time that is the same every day.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Schedule a call

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: PixelDateTimePicker(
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
  const PixelApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `helperText`: The help text under it.
- `value`: The day and the time; null shows `hintText`.
- `onChanged`: Called with the day and the time when the user presses OK; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `currentDate`: The day marked as today; the device's date when null.
- `alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.

API: [PixelDateTimePicker](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
