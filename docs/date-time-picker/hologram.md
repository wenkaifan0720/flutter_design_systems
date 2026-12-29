# Date-time picker in Hologram

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hologram.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/hologram.md) for a time that is the same every day.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Schedule a call

Enter or Space opens it with the keys on the calendar's days; Tab goes on to the time, then Cancel and OK. Enter in the time field gives the day and the time together; Escape drops them and closes it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    child: HologramDateTimePicker(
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
  const HologramApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen moment; null shows `hintText`.
- `onChanged`: Called with the moment committed; null turns the field off.
- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `labelText`: What it asks for, over it.
- `hintText`: Words shown while nothing is chosen.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it, in place of `helperText`.
- `required`: Whether a moment is required: a star after the label, and said.
- `currentDate`: Today; null: the clock's.
- `selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `focusNode`: Its focus; null: its own.
- `style`: Overrides for the field and the time, as `HologramDatePicker.style` reads them, over `HologramThemeData.datePickerStyle`.
- `calendarStyle`: Overrides for the calendar, as `HologramCalendar.style` reads them.

API: [HologramDateTimePicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
