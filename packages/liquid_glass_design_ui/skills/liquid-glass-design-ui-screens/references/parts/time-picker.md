# Time picker: `GlassDatePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`GlassNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`GlassDatePicker(…)`

- `required DateTime value`: The chosen day and time.
- `required ValueChanged<DateTime>? onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `GlassDatePickerMode mode = GlassDatePickerMode.date`: A day (`GlassDatePickerMode.date`), a time, or a day and a time.
- `DateTime? currentDate`: Today, its number in the accent colour on a faint disc of it in the calendar; null: the device's today.
- `bool Function(DateTime)? selectableDayPredicate`: Which days the calendar lets be chosen, beside the bounds; null for all.
- `bool? alwaysUse24HourFormat`: A 24-hour clock; null: as the device's settings or else the language say.
- `GlassTextFieldStyle? fieldStyle`: With a Mac's sizes, what the typed day and time lie in: a white box with a line (`GlassTextFieldStyle.bordered`) when null, or a grey capsule (`GlassTextFieldStyle.filled`).
- `String? semanticLabel`: What a screen reader calls it, as the label beside it reads.
- `String? errorText`: What is wrong with the day or the time, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassDatePickerMode`: `date`, `time`, `dateAndTime`

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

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
```
