# Time picker in Streamline

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/streamline.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/streamline.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md) for a length of time, such as 45 minutes.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set a reminder time

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  StreamlineTimeOfDay? reminder = const StreamlineTimeOfDay(
    hour: 9,
    minute: 30,
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamlineTimeField(
          label: 'Reminder',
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
  const StreamlineApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The chosen time.
- `onChanged`: Called with the chosen time; null disables the field.
- `label`: The label above it.
- `hintText`: Shown while no time is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `minuteStep`: The steps of the minutes, a number that divides 60.
- `alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `focusNode`: The focus node; null creates one.

API: [StreamlineTimePicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
