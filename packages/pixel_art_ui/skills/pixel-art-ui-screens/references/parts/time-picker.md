# Time picker: `PixelTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`PixelDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`PixelNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`PixelTimeField(…)`

- `required PixelTime? value`: The time; null while the field is empty.
- `required ValueChanged<PixelTime?>? onChanged`: Called with the new time; null disables it.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `bool? alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

Used with it: [`PixelGapY`](page.md).

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  PixelTime? reminder = const PixelTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelTimeField(
          labelText: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const PixelGapY(6),
        Text(
          reminder == null
              ? 'Set a time'
              : "Reminder: ${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}
```
