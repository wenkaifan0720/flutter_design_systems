# Date-time picker in Liquid Glass

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/liquid_glass.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/liquid_glass.md) for a time that is the same every day.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Schedule a call

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      const Text('Call starts'),
      GlassDatePicker(
        semanticLabel: 'Call starts',
        mode: GlassDatePickerMode.dateAndTime,
        value: starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (next) => setState(() => starts = next),
      ),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `mode`: A day (`GlassDatePickerMode.date`), a time, or a day and a time.
- `value`: The chosen day and time.
- `onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `alwaysUse24HourFormat`: A 24-hour clock; null: as the device's settings or else the language say.
- `semanticLabel`: What a screen reader calls it, as the label beside it reads.

API: [GlassDatePicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
