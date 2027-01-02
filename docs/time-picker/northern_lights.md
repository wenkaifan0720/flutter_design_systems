# Time picker in Northern Lights

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/northern_lights.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/northern_lights.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/northern_lights.md) for a length of time, such as 45 minutes.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Set a reminder time

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AuroraTimeOfDay? reminder = const AuroraTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraTimeField(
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

void main() => runApp(
  const AuroraApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null while it isn't complete.
- `onChanged`: Called with the new time, or with null while it isn't complete; null disables it.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `showSeconds`: Whether it has seconds.
- `alwaysUse24HourFormat`: Whether it has 24 hours; null follows the device.
- `semanticLabel`: The name for a screen reader, if there is no `labelText`.

API: [AuroraTimeField](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
