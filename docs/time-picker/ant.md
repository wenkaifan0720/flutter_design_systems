# Time picker in Ant Design

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/ant.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ant.md) for a length of time, such as 45 minutes.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Set a reminder time

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AntTimeOfDay? reminder = const AntTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntTimePicker(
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
  const AntApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null while the field is not filled.
- `onChanged`: Called with the time once it is whole, or null when a part is taken away; null turns the field off.
- `showSeconds`: Whether it has seconds.
- `minuteStep`: How many minutes one row of the list is from the next.
- `alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

API: [AntTimePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In a field each part of the time is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
