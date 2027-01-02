# Time picker in Civic

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/civic.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/civic.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md) for a length of time, such as 45 minutes.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Set a reminder time

Civic takes the time in two boxes, for the hour and the minutes.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  RawTimeOfDay? reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: reminder,
        onChanged: (next) => setState(() => reminder = next),
      ),
      Text(switch (reminder) {
        null => 'No reminder set',
        final time =>
          'Reminder at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null for none.
- `onChanged`: Called with the time when it is complete, and with null when a part of it is deleted.
- `labelText`: The label.
- `helperText`: The help text under the label, such as an example.
- `alwaysUse24HourFormat`: Whether it uses 24 hours; as the device or the language does when null.

API: [CivicTimeInput](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTimeInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
