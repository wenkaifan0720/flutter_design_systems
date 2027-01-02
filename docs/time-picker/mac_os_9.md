# Time picker in Mac OS 9

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/mac_os_9.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/mac_os_9.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/mac_os_9.md) for a length of time, such as 45 minutes.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set a reminder time

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  MacOs9TimeOfDay? reminder = const MacOs9TimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MacOs9TimeField(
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
  const MacOs9App(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null for none.
- `onChanged`: Called with the new time, or with null when a part of it is cleared; null disables the field.
- `showSeconds`: Whether it has a place for the seconds.
- `onEditingComplete`: Called when the user presses Return.
- `labelText`: The label before it.
- `helperText`: What helps to fill it in, in small letters under the field.
- `errorText`: What is wrong with the time, in red under the field.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9TimeField](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
