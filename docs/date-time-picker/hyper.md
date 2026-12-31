# Date-time picker in HyperOS

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hyper.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/hyper.md) for a time that is the same every day.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Schedule a call

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    child: HyperDateTimePicker(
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
  const HyperApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The chosen day and time; null for none.
- `onChanged`: Called with the new day and time, or with null when they are cleared; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `currentDate`: The day marked as today; null takes that of the device.
- `selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `alwaysUse24HourFormat`: Whether it has 24 hours; null follows the device.
- `clearable`: Whether the calendar has a button that clears the day and the time.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `HyperThemeData.selectStyle`.

API: [HyperDateTimePicker](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
