# Time picker in Frosted Glass

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/frosted.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/frosted.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md) for a length of time, such as 45 minutes.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Set a reminder time

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const FrostedTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedTimePicker(
            value: reminder,
            onChanged: (next) => setState(() => reminder = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time.
- `onChanged`: Called with the time when a wheel stops; null disables it.

API: [FrostedTimePicker](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
