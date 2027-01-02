# Time picker in Material (Flutter)

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/material.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material.md) for a length of time, such as 45 minutes.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Set a reminder time

```dart
import 'package:material_ui/material_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const TimeOfDay(hour: 9, minute: 30);

  Future<void> pick() async {
    final next = await showTimePicker(
      context: context,
      initialTime: reminder,
      helpText: 'Reminder',
    );
    if (next != null && mounted) setState(() => reminder = next);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      OutlinedButton.icon(
        onPressed: pick,
        icon: const Icon(Icons.schedule),
        label: Text(reminder.format(context)),
      ),
      const SizedBox(height: 12),
      Text(
        "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
      ),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SetReminder())),
  ),
);
```

## Parameters

- `context`: Where the dialog opens.
- `initialTime`: The time chosen when the dialog opens.
- `initialEntryMode`: Opens on the dial or on a typed time.
- `helpText`: The dialog's heading.
- `orientation`: Lays the dial out in portrait or landscape.

API: [showTimePicker](https://pub.dev/documentation/material_ui/latest/material_ui/showTimePicker.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
