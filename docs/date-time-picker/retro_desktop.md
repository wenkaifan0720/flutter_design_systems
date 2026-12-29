# Date-time picker in Retro Desktop

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/retro_desktop.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/retro_desktop.md) for a time that is the same every day.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Schedule a call

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopDateTimePicker(
        labelText: 'Call starts',
        value: starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (next) => setState(() => starts = next),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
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
- `field`: A day and a time typed in one sunk box, the figure the keys are on in the highlight as a clock's spin box shows it; the calendar button opens the date dialog with the time under the month.

API: [RetroDesktopDateTimePicker](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
