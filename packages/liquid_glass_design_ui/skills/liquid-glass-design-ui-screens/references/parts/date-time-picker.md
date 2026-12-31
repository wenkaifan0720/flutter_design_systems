# Date-time picker: `GlassDatePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

## How it is made

With the constructors and parameters on the page [Date picker](date-picker.md): it is the same component.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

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
```
