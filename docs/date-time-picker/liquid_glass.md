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

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
