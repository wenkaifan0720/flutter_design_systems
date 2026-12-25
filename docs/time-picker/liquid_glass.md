# Time picker in Liquid Glass

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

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
              mode: GlassDateWheelMode.time,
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

- `mode`: A day (`GlassDateWheelMode.date`), a time, or a day and a time.
- `value`: The chosen day and time.
- `onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `use24HourFormat`: A 24-hour clock; null: the platform's choice.
- `semanticLabel`: What a screen reader calls it, as the label beside it reads.
- `GlassDateWheel`: The time’s wheels on the page, for a time chosen in place.

API: [GlassDatePicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
