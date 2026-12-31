# Time picker: `SpectrumTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`SpectrumDatePicker`](date-time-picker.md) for a time on a certain day.
- [`SpectrumNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`SpectrumTimeField(…)`

- `required SpectrumTimeOfDay? value`: The time; null while it isn't complete.
- `required ValueChanged<SpectrumTimeOfDay?>? onChanged`: Called with the time when it is complete, and with null when a part of it is deleted; null disables it.
- `bool showSeconds = false`: Whether it has seconds too.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set a reminder time

Move the reminder from 09:30 to another time. In some design systems the hour and the minutes are on the page, in others the picker opens from the time.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  SpectrumTimeOfDay? reminder = const SpectrumTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpectrumTimeField(
          labelText: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const SizedBox(height: 12),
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
