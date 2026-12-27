# Date-time picker in Backlit

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/backlit.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/backlit.md) for a time that is the same every day.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Schedule a call

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    child: BacklitDateTimePicker(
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
  const BacklitApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen moment.
- `onChanged`: Called with the moment chosen; null disables it.
- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `labelText`: The words over it.
- `hintText`: Shown while no moment is chosen.
- `helperText`: Help under it.
- `errorText`: An error under it.
- `currentDate`: Today; the clock's day when null.
- `selectableDayPredicate`: Whether a day can be chosen.
- `alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `focusNode`: Its focus.
- `required`: Whether it has to be filled in.

API: [BacklitDateTimePicker](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time commits; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
