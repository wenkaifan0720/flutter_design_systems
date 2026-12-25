# Time picker in Civic

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/civic.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md) for a length of time, such as 45 minutes.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Set a reminder time

Civic asks for the time in boxes, the hour and the minutes, typed as the reader knows it.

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

- `value`: The time; null while it is not given.
- `onChanged`: Receives the time typed.
- `labelText`: Asks for the time.
- `helperText`: Gives an example (“For example, 9:30 AM”).
- `alwaysUse24HourFormat`: Asks for the hour from 0 to 23, with no AM or PM.

API: [CivicTimeInput](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTimeInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
