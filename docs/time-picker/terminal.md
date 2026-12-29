# Time picker in Terminal

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/terminal.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/terminal.md) for a length of time, such as 45 minutes.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Set a reminder time

Focus the time field and press Up or Down to step by 15 minutes.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  TermTime? reminder = const TermTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermTimeField(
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
  const TermApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `labelText`: Names the time entry.
- `value`: Selected reminder time.
- `onChanged`: Receives the parsed time, or null for an incomplete value.

API: [TermTimeField](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** In a field each part of the time is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
