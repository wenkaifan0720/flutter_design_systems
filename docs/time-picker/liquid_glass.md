# Time picker in Liquid Glass

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/liquid_glass.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/liquid_glass.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md) for a length of time, such as 45 minutes.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Set a reminder time

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});

  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text('Reminder'),
            GlassDatePicker(
              semanticLabel: 'Reminder',
              mode: GlassDatePickerMode.time,
              value: reminder,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              onChanged: (next) => setState(() => reminder = next),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `mode`: A day (`GlassDatePickerMode.date`), a time, or a day and a time.
- `value`: The chosen day and time.
- `onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `alwaysUse24HourFormat`: A 24-hour clock; null: as the device's settings or else the language say.
- `semanticLabel`: What a screen reader calls it, as the label beside it reads.
- `GlassDateWheel`: Wheels on the page to choose a date or a time.

API: [GlassDatePicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
